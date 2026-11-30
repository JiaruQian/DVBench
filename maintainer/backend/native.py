import copy
import json
from pathlib import Path
import re
import shutil

from common import inventory, load, relative
from validate_submission import debug_restrictions, source_view, validate_include_literals


def parameter_value(value):
    if isinstance(value, (int, bool)):
        return int(value)
    text = str(value).replace('_', '')
    match = re.fullmatch(r"(\d+)?'([sS])?([bodhBODH])([0-9a-fA-F]+)", text)
    if match:
        result = int(match[4], {'b': 2, 'o': 8, 'd': 10, 'h': 16}[match[3].lower()])
        if match[2] and match[1] and result & (1 << (int(match[1]) - 1)):
            result -= 1 << int(match[1])
        return result
    if re.fullmatch(r'-?\d+', text):
        return int(text)
    if text.startswith('"') and text.endswith('"'):
        return int.from_bytes(json.loads(text).encode(), 'big')
    return 'logic' if text == 'logic[0:0]' else text


def required_parameters(config):
    from evaluation_repairs import configuration
    repaired = configuration(config)
    profiles = repaired.get('parameter_matrix')
    if config['task_id'] == 'dv-062':
        profiles = [dict(FTZ=0), dict(FTZ=1)]
    if config['task_id'] == 'dv-083':
        profiles = [dict(repaired['model_interface']['parameters'], **profile) for profile in config['profiles']]
    if config['task_id'] == 'dv-069':
        profiles = [dict(SOFT_THREAD=4, HARD_THREAD=4, MAX_ITER=1)]
    if profiles is None:
        profiles = [repaired['model_interface'].get('parameters', {})]
    return [{name: parameter_value(value) for name, value in profile.items()} for profile in profiles]


def snapshot(source, destination):
    source = Path(source)
    if source.is_symlink() or not source.is_dir():
        raise ValueError('Submission must be an ordinary directory')
    files = []
    total = 0
    for path in sorted(source.rglob('*')):
        if path.is_symlink() or (not path.is_file() and not path.is_dir()):
            raise ValueError('Links and special files are forbidden')
        if path.is_file():
            relative(path.relative_to(source).as_posix())
            if path.stat().st_nlink != 1:
                raise ValueError('Hard links are forbidden')
            total += path.stat().st_size
            files.append(path)
    if len(files) > 4096 or total > 64 * 1024 * 1024:
        raise ValueError('Submission exceeds file or byte limits')
    destination.mkdir(parents=True, exist_ok=False)
    for path in files:
        target = destination / path.relative_to(source)
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(path.read_bytes())
        target.chmod(0o444)
    return inventory(destination)


def sources(submission, task, config):
    from model_contract import slang
    parser = slang()
    declarations = set()
    instantiated = set()
    dut_instances = set()
    candidate_code = []
    names = (submission / 'sources.f').read_text().splitlines()
    if not names or len(set(names)) != len(names) or 'model/model.sv' not in names:
        raise ValueError('sources.f must contain distinct sources and model/model.sv')
    for name in names:
        relative(name)
        if Path(name).suffix not in ('.sv', '.v') or not (submission / name).is_file():
            raise ValueError('Invalid or missing compilation source')
    hidden_hashes = {value for name, value in inventory(task / config['rtl_root']).items()}
    hidden_declarations = set()
    hidden_headers = set()
    for hidden in (task / config['rtl_root']).rglob('*'):
        if hidden.is_file() and hidden.suffix in ('.sv', '.v', '.svh', '.vh'):
            hidden_code = source_view(hidden.read_text(errors='replace'), mask_strings=True)
            hidden_declarations.update(re.findall(r'\b(?:module|interface|program|package|primitive)\s+(?:(?:automatic|static)\s+)?([A-Za-z_]\w*)', hidden_code))
            hidden_headers.add(hidden.name)
    for path in submission.rglob('*'):
        if path.suffix not in ('.sv', '.v', '.svh', '.vh') or not path.is_file():
            continue
        text = path.read_text()
        validate_include_literals(text)
        for match in re.finditer(r'`include\s+"([^"]+)"', source_view(text)):
            if match[1] != 'uvm_macros.svh':
                included = relative(match[1])
                if included.name in hidden_headers:
                    raise ValueError('Candidate include collides with a hidden design header')
                if not (submission / included).is_file() and not (path.parent / included).is_file():
                    raise ValueError('Include outside the candidate snapshot')
        tree = parser.syntax.SyntaxTree.fromText(text, name=str(path))

        def inspect(node):
            kind = str(node.kind).split('.')[-1]
            if kind in ('ModuleDeclaration', 'InterfaceDeclaration', 'ProgramDeclaration'):
                declarations.add(node.header.name.valueText)
            if kind == 'HierarchyInstantiation':
                ancestor = node.parent
                while ancestor is not None and str(ancestor.kind).split('.')[-1] not in ('ModuleDeclaration', 'InterfaceDeclaration', 'ProgramDeclaration'):
                    ancestor = ancestor.parent
                if ancestor is not None:
                    instantiated.add(node.type.valueText)
                    if node.type.valueText == config['dut_top']:
                        dut_instances.update(instance.decl.name.valueText for instance in node.instances if getattr(instance, 'decl', None) is not None)

        tree.root.visit(inspect)
        code = source_view(text, mask_strings=True)
        candidate_code.append(code)
        declared = set(re.findall(r'\b(?:module|interface|program|package|primitive)\s+(?:(?:automatic|static)\s+)?([A-Za-z_]\w*)', code))
        if declared & hidden_declarations:
            raise ValueError('Candidate may not redefine hidden design or library declarations')
        if re.search(r'\bmodule\s+(?:automatic\s+)?' + re.escape(config['dut_top']) + r'\b', code):
            raise ValueError('Candidate may not define the DUT')
        if re.search(r'\b(?:uvm_hdl_\w+|bind|force|release)\b', code) or re.search(r'\bimport\s*"DPI', source_view(text)):
            raise ValueError('HDL hierarchy access or DPI is forbidden')
        policy_text = text
        if config.get('authorized_program_data') and config['task_id'] in ('dv-057', 'dv-081', 'dv-087'):
            for match in re.finditer(r'\$readmem[hb]\s*\(([^;]+)\)', source_view(text)):
                if not re.fullmatch(r'\s*(?:PROGRAM_FILE|"[A-Za-z0-9_-]+\.mem")\s*,\s*[A-Za-z_]\w*\s*', match[1]):
                    raise ValueError('Only declared program data may be read')
            for match in re.finditer(r'PROGRAM_FILE\s*(?:=\s*([^,;)\n]+)|\(\s*([^)]*)\))', source_view(text)):
                value = (match[1] or match[2]).strip()
                if not re.fullmatch(r'"(?:[A-Za-z0-9_-]+\.mem)?"', value):
                    raise ValueError('Program filenames must be literal local .mem names')
            policy_text = re.sub(r'\$readmem[hb]\b', '$display', text)
        debug_restrictions(policy_text, config)
        from common import sha
        if sha(path) in hidden_hashes:
            raise ValueError('Candidate contains hidden RTL')
    if instantiated - declarations - {config['dut_top']}:
        raise ValueError('Only candidate modules and the published DUT may be instantiated')
    ports = {port['name'] for port in config['model_interface']['ports']}
    for instance in dut_instances:
        pattern = r'\b' + re.escape(instance) + r'\s*(?:\[[^\]]+\]\s*)?\.\s*([A-Za-z_]\w*)(\s*\.)?'
        for match in re.finditer(pattern, '\n'.join(candidate_code)):
            if match[1] not in ports or match[2]:
                raise ValueError('DUT hierarchy access is restricted to public native ports')
    return names


def bindings(submission, task, config, overrides=None):
    import pyslang as parser
    options = parser.ast.CompilationOptions()
    options.topModules = {config['submission_top']}
    options.defaultTimeScale = parser.TimeScale.fromString('1ns/1ps')
    if overrides:
        options.paramOverrides = [config['submission_top'] + '.' + name + '=' + str(value) for name, value in overrides.items()]
    options.flags |= parser.ast.CompilationFlags.RelaxEnumConversions
    compilation = parser.ast.Compilation(parser.Bag([options]))
    from runtime_policy import ordered_sources
    all_paths = [task / config['rtl_root'] / name for name in ordered_sources(task, config)]
    all_paths += [submission / name for name in (submission / 'sources.f').read_text().splitlines()]
    include_options = parser.parsing.PreprocessorOptions()
    from compiler import defines
    include_options.predefines = defines(config)
    include_options.additionalIncludePaths = [str(submission), str(task / config['rtl_root'])] + [str(task / config['rtl_root'] / name) for name in config.get('include_dirs', [])] + sorted({str(path.parent) for path in all_paths})
    source_manager = parser.SourceManager()
    compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromFiles([str(path) for path in all_paths if path.suffix in ('.sv', '.v')], source_manager, parser.Bag([include_options])))
    top = next((item for item in compilation.getRoot().topInstances if item.name == config['submission_top']), None)
    if top is None:
        raise ValueError('Published top could not be elaborated')
    instances = []
    visited = 0

    def walk(symbol):
        nonlocal visited
        visited += 1
        if visited > 100000:
            raise ValueError('Hierarchy exceeds elaboration limit')
        kind = str(symbol.kind).split('.')[-1]
        if kind == 'Instance':
            if symbol.body.name == config['dut_top']:
                parameters = {}
                for parameter in symbol.body.parameters:
                    if not parameter.isLocalParam:
                        if hasattr(parameter, 'value'):
                            constant = parameter.value
                            if constant.hasUnknown():
                                raise ValueError('Native parameter contains unknown bits')
                            value = int(constant.value) if isinstance(constant.value, parser.SVInt) else json.dumps(constant.value)
                        else:
                            value = str(parameter.targetType.type)
                        parameters[parameter.name] = parameter_value(value)
                instances.append(dict(scope=symbol.hierarchicalPath, parameters=parameters))
                return
            walk(symbol.body)
        elif kind in ('InstanceBody', 'GenerateBlock', 'GenerateBlockArray') and not getattr(symbol, 'isUninstantiated', False):
            for child in symbol:
                walk(child)

    walk(top)
    matrix = required_parameters(config)
    if config['task_id'] == 'dv-075':
        rtl = (task / config['rtl_root'] / 'axis_realign.v').read_text()
        for name in ('INPUT_BIG_ENDIAN', 'OUTPUT_BIG_ENDIAN'):
            uses = [line.strip() for line in rtl.splitlines() if name in line]
            if uses != [f'parameter {name}="TRUE";', f'if({name}=="TRUE") begin']:
                raise ValueError('Endian parameter equivalence requires requalification')
    minimum, maximum = config.get('native_instance_range', [1, len(matrix)])
    if not minimum <= len(instances) <= maximum:
        raise ValueError('Native DUT instance count outside the published range')
    if not instances:
        raise ValueError('No elaborated native DUT')
    matched = set()
    for instance in instances:
        actual = instance['parameters']
        if config['task_id'] == 'dv-081':
            number = actual.get('PROGRAM_FILE')
            if not isinstance(number, int) or number < 0:
                raise ValueError('PROGRAM_FILE must be a literal local filename')
            filename = number.to_bytes((number.bit_length() + 7) // 8, 'big').decode()
            if filename and (not re.fullmatch(r'[A-Za-z0-9_-]+\.mem', filename) or not any((root / filename).is_file() for root in (submission, task / config.get('data_root', 'runtime_data')))):
                raise ValueError('PROGRAM_FILE must name a supplied local .mem file')
            matched.update(range(len(matrix)))
            continue
        if config['task_id'] == 'dv-087':
            if not 0 <= actual.get('R_MAX_MM', -1) <= 65535 or any(not -32768 <= actual.get(key, 65536) <= 32767 for key in ('TEMP_Q15_COLD', 'TEMP_Q15_HOT')):
                raise ValueError('VGA parameter outside the published domain')
            matched.update(range(len(matrix)))
            continue
        if config['task_id'] == 'dv-075':
            actual = {name: (int.from_bytes(b'FALSE', 'big') if name in ('STREAM_BIG_ENDIAN', 'MEM_BIG_ENDIAN') and value == 0 else value) for name, value in actual.items()}
        accepted = [index for index, expected in enumerate(matrix) if all(actual.get(name) == value for name, value in expected.items())]
        if not accepted:
            raise ValueError('Native parameters differ from the published evaluation profiles: ' + str(actual))
        matched.update(accepted)
    if matched != set(range(len(matrix))):
        raise ValueError('Submission does not instantiate every required parameter profile')
    ports = {port['name'] for port in config['model_interface']['ports']}
    for path in submission.rglob('*'):
        if not path.is_file() or path.suffix not in ('.sv', '.v', '.svh', '.vh'):
            continue
        code = source_view(path.read_text(), mask_strings=True)
        for instance in instances:
            leaf = re.sub(r'\[\d+\]', '', instance['scope'].split('.')[-1])
            for match in re.finditer(r'\b' + re.escape(leaf) + r'(?:\s*\[[^\]]+\])?\s*\.\s*(\w+)(\s*\.)?', code):
                if match[1] not in ports or match[2]:
                    raise ValueError('Only public native DUT ports may be observed')
    return instances


def compile_inputs(task, submission, config, variant):
    from runtime_policy import ordered_sources
    candidate_sources = sources(submission, task, config)
    rtl = task / (config['rtl_root'] if variant == 'golden' else config['mutant_root'].format(variant=variant))
    files = {'submission/' + name: (submission / name).read_bytes() for name in inventory(submission)}
    files.update({'rtl/' + name: (rtl / name).read_bytes() for name in inventory(rtl)})
    data = {}
    data_root = task / relative(config.get('data_root', 'data'))
    data_files = config.get('runtime_data_files')
    if data_files is None:
        data_files = list(inventory(data_root))
    if not isinstance(data_files, list) or len(set(data_files)) != len(data_files):
        raise ValueError('Runtime data must name distinct ordinary files')
    for name in data_files:
        source = data_root / relative(name)
        if source.is_symlink() or not source.is_file():
            raise ValueError('Missing or linked runtime data: ' + name)
        data[name] = source.read_bytes()
    if config.get('authorized_program_data'):
        data.update({path.name: path.read_bytes() for path in submission.glob('*.mem')})
    ordered = ['rtl/' + name for name in ordered_sources(task, config)] + ['submission/' + name for name in candidate_sources]
    return files, ordered, data


def profile_views(task, submission, output):
    config = load(task / 'task.json')
    profiles = config.get('parameter_profiles', [])
    if not profiles:
        return [(task, submission, config, None)]
    views = []
    for profile in profiles:
        name = profile['profile']
        relative(name)
        source = submission / 'profiles' / name
        if not (source / 'sources.f').is_file():
            raise ValueError('Missing required profile: ' + name)
        target = output / 'views' / name
        target.mkdir(parents=True)
        files = inventory(submission) if not profile.get('task') else {}
        mapping = {filename: submission / filename for filename in files}
        mapping.update({filename: source / filename for filename in inventory(source)})
        model = submission / 'model/model.sv'
        if 'model/model.sv' in mapping and mapping['model/model.sv'].read_bytes() != model.read_bytes():
            raise ValueError('Profile model differs from shared root model')
        mapping['model/model.sv'] = model
        for filename, original in mapping.items():
            destination = target / filename
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(original.read_bytes())
        child = task / profile['task'] if profile.get('task') else task
        effective = load(child / 'task.json')
        if not profile.get('task'):
            effective = copy.deepcopy(effective)
            parameters = {key: (int.from_bytes(value.encode(), 'big') if isinstance(value, str) else value) for key, value in profile.items() if key != 'profile'}
            effective['parameter_matrix'] = [parameters]
            effective['native_instance_range'] = [1, 3] if config['task_id'] == 'dv-017' else [1, 1]
        views.append((child, target, effective, profile))
    return views
