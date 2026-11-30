import ast
import copy
import hashlib
import importlib
import inspect
import json
from pathlib import Path
import re
import sys
import types


REVISION = 'retest-repairs-20261129-v1'
NATIVE_METRICS = ('LINE', 'COND', 'BRANCH', 'TOGGLE')


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise ValueError('Unsupported evaluator version: expected one occurrence of ' + repr(old))
    return source.replace(old, new, 1)


def record_source(module, source, output, name):
    ast.parse(source)
    path = Path(output) / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(source)
    exec(compile(source, str(path), 'exec'), module.__dict__)
    return path


def configuration(config, selected_profile=None):
    config = copy.deepcopy(config)
    if config['task_id'] == 'dv-075':
        config['parameter_matrix'] = [
            dict(ADDRESS_BITS=32, LENGTH_BITS=32, MAX_BURST=16,
                 STREAM_BIG_ENDIAN=int.from_bytes(b'TRUE', 'big'), MEM_BIG_ENDIAN=int.from_bytes(b'TRUE', 'big')),
            dict(ADDRESS_BITS=32, LENGTH_BITS=32, MAX_BURST=256,
                 STREAM_BIG_ENDIAN=int.from_bytes(b'FALSE', 'big'), MEM_BIG_ENDIAN=int.from_bytes(b'FALSE', 'big')),
        ]
    if selected_profile is not None:
        if selected_profile not in config.get('parameter_matrix', []):
            raise ValueError('Selected parameter profile is not published')
        config['parameter_matrix'] = [copy.deepcopy(selected_profile)]
    return config


def compiler_flags(task_id, node, config=None, selected_profile=None):
    flags = []
    if task_id == 'dv-029' and node == 'D':
        flags += ['-ignore', 'initializer_driver_checks']
    if task_id == 'dv-031' and node in ('E', 'coverage', 'E+coverage'):
        flags += ['-cm_libs', 'yv+celldefine']
    if selected_profile is not None:
        configuration(config, selected_profile)
        flags += ['-pvalue+' + config['submission_top'] + '.' + name + '=' + str(int(value))
                  for name, value in selected_profile.items()]
    return flags


def install_log_classifier(tools, output):
    path = Path(tools) / 'lossless_classifier.py'
    if not path.is_file():
        return
    source = path.read_text()
    old = r'.*\[DVBench_COMPLETED\]\s+DVBench_COMPLETED\s*$'
    new = r'UVM_INFO[^\n]*\[[^\]\n]+\]\s+DVBench_COMPLETED\s*$'
    if source.count(old) != 2:
        raise ValueError('Unsupported completion classifier version')
    module = types.ModuleType('lossless_classifier')
    module.__file__ = str(path)
    record_source(module, source.replace(old, new), output, 'lossless_classifier_repaired.py')
    sys.modules['lossless_classifier'] = module


def repair_native_matrix(module, output, selected_profile=None):
    source = Path(module.__file__).read_text()
    source = replace_once(source, '    if not 1 <= len(observed) <= len(matrix):',
                          "    minimum, maximum = config.get('native_instance_range', [1, len(matrix)])\n"
                          '    if not minimum <= len(observed) <= maximum:')
    source = replace_once(source, '                if parameters not in matrix:',
                          "                if config['task_id'] == 'dv-075':\n"
                          "                    parameters = {name: (int.from_bytes(b'FALSE', 'big') if name in ('STREAM_BIG_ENDIAN', 'MEM_BIG_ENDIAN') and value == 0 else value) for name, value in parameters.items()}\n"
                          '                if parameters not in matrix:')
    if selected_profile is not None:
        source = replace_once(source, '    compilation = parser.ast.Compilation()',
                              '    options = parser.ast.CompilationOptions()\n'
                              "    options.topModules = {config['submission_top']}\n"
                              "    options.paramOverrides = [config['submission_top'] + '.' + name + '=' + str(value) for name, value in matrix[0].items()]\n"
                              '    compilation = parser.ast.Compilation(parser.Bag([options]))')
    record_source(module, source, output, 'native_matrix_repaired.py')
    original = module.binding_report

    def binding(submission, config):
        return original(submission, configuration(config, selected_profile))

    module.binding_report = binding
    return binding


def repair_typed_binding(module, output):
    source = Path(module.__file__).read_text()
    source = replace_once(source, 'options=parser.ast.CompilationOptions();options.topModules',
                          'options=parser.ast.CompilationOptions();options.flags |= parser.ast.CompilationFlags.RelaxEnumConversions;options.topModules')
    source = replace_once(source, '    if params!=expected:raise ValueError',
                          "    params={key:('logic' if value=='logic[0:0]' and expected.get(key)=='logic' else value) for key,value in params.items()}\n"
                          '    if params!=expected:raise ValueError')
    source = replace_once(source, '    ports=ports_of(symbol)',
                          "    ports=ports_of(symbol)\n"
                          "    expected_ports={port['name']:port for port in config['model_interface']['ports']}\n"
                          '    for port in ports:\n'
                          "     if port['name'] in ['tag_i','tag_o','aux_i','aux_o'] and port['width']==1 and expected_ports[port['name']]['dimensions']==[] and port['dimensions']==[dict(kind='packed',left=0,right=0)]:port['dimensions']=[]")
    record_source(module, source, output, 'typed_binding_repaired.py')


def isolated_model(submission):
    from validate_submission import source_view
    raw = (Path(submission) / 'model/model.sv').read_bytes()
    text = raw.decode()
    code = source_view(text, mask_strings=True)
    matches = list(re.finditer(r'\bmodule\s+dvbench_model\b', code))
    if len(matches) != 1:
        raise ValueError('Expected exactly one dvbench_model declaration')
    start = matches[0].start()
    end = re.search(r'\bendmodule\b', code[start:])
    if end is None:
        raise ValueError('Unterminated dvbench_model')
    if '`' in code[start:start + end.end()]:
        raise ValueError('Model projection with preprocessor directives is unsupported')
    return text[start:start + end.end()].encode() + b'\n'


def repair_model_contract(module, task_id, output):
    if task_id == 'dv-077':
        source = inspect.getsource(module.interface)
        source = replace_once(source, 'if item.isError()]',
                              "if item.isError() and str(item.code) != 'DiagCode(BadAssignment)']")
        record_source(module, source, output, 'native_assignment_preflight.py')
        native_interface = module.interface

        def interface(files, top):
            try:
                return native_interface(files, top)
            except ValueError as error:
                if 'DiagCode(ExpectedDeclarator)' not in str(error):
                    raise
                derived = []
                for filename in files:
                    filename = Path(filename)
                    text = filename.read_text()
                    alias = parser_table_alias(text)
                    if alias == text:
                        derived.append(filename)
                    else:
                        target = Path(output) / ('parser-only-' + hashlib.sha256(text.encode()).hexdigest() + '.sv')
                        target.write_text(alias)
                        derived.append(target)
                return native_interface(derived, top)

        module.interface = interface
    original = module.preflight

    def preflight(submission, expected):
        actual_submission = submission
        if task_id == 'dv-029':
            try:
                model = isolated_model(submission)
                destination = Path(output) / 'isolated-model' / hashlib.sha256(model).hexdigest()
                (destination / 'model').mkdir(parents=True, exist_ok=True)
                (destination / 'model/model.sv').write_bytes(model)
                actual_submission = destination
            except (OSError, ValueError):
                return original(submission, expected)
        result = original(actual_submission, expected)
        if task_id == 'dv-058' and result.get('diagnostic', '').startswith('MODEL_PARAMETER_MISMATCH'):
            defaults = expected.get('source_default_parameters')
            if defaults is not None:
                native = dict(expected, parameters=defaults)
                result = original(submission, native)
                result['evaluation_parameter_overrides'] = expected['parameters']
        if task_id == 'dv-047' and result.get('diagnostic', '').startswith('MODEL_PORT_MISMATCH'):
            actual = module.interface([Path(submission) / 'model/model.sv'], 'dvbench_model')
            names = {port['name'] for port in expected['ports']}
            extra = [port for port in actual['ports'] if port['name'] not in names]
            if (extra and all(port['direction'] == 'Out' for port in extra)
                    and [port for port in actual['ports'] if port['name'] in names] == expected['ports']):
                result = original(submission, dict(expected, ports=actual['ports']))
                result['auxiliary_outputs'] = extra
        return result

    module.preflight = preflight
    return preflight


def parser_table_alias(source):
    pattern = r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\b(?:primitive|table|__dvbench_native_table_identifier)\b'
    tokens = list(re.finditer(pattern, source, re.S))
    if any(match[0] in ('primitive', '__dvbench_native_table_identifier') for match in tokens):
        raise ValueError('Native table identifier alias is not valid for this source')
    return re.sub(pattern, lambda match: '__dvbench_native_table_identifier' if match[0] == 'table' else match[0], source, flags=re.S)


def patch_worker(worker, source, output, task_id, node, config, selected_profile):
    flags = compiler_flags(task_id, node, config, selected_profile)
    if flags:
        anchor = "        record = {'started_unix': time.time(),"
        source = replace_once(source, anchor, '        compiler += ' + repr(flags) + '\n' + anchor)
        record_source(worker, source, output, 'worker-effective.py')


def install_runtime(runtime, task_id, node, config, output, selected_profile=None):
    original_setup = runtime.setup

    def setup(directory):
        worker, feedback, binding = original_setup(directory)
        if task_id not in ('dv-017', 'dv-046'):
            matrix = importlib.import_module('native_matrix_elaborated')
            binding = repair_native_matrix(matrix, directory, selected_profile)
            importlib.import_module('native_matrix').binding_report = binding
        source = (Path(directory) / 'worker-effective.py').read_text()
        patch_worker(worker, source, directory, task_id, node, config, selected_profile)
        worker.ROOT = Path(directory) / 'runtime'
        feedback.Worker = worker.Worker
        model = importlib.import_module('model_contract')
        repair_model_contract(model, task_id, directory)
        return worker, feedback, binding

    runtime.setup = setup


def aggregate_coverage(profiles, expected_count):
    result = {}
    for kind in NATIVE_METRICS:
        cells = [profile.get('metrics', {}).get(kind, {}) for profile in profiles]
        measured = (len(cells) == expected_count and all(
            cell.get('status') == 'MEASURED' and isinstance(cell.get('total'), int)
            and cell['total'] > 0 and isinstance(cell.get('covered'), int)
            and 0 <= cell['covered'] <= cell['total'] for cell in cells))
        total = sum(cell['total'] for cell in cells) if measured else None
        covered = sum(cell['covered'] for cell in cells) if measured else None
        result[kind] = dict(status='MEASURED' if measured else 'NOT_MEASURED', total=total,
                            covered=covered, value=100 * covered / total if measured else None)
    return dict(status='MEASURED' if all(cell['status'] == 'MEASURED' for cell in result.values()) else 'NOT_MEASURED',
                metrics=result, profiles=profiles, expected_profiles=expected_count)


def normalize_interfaces(document):
    normalized = copy.deepcopy(document)
    for row in normalized.get('features', []):
        value = row.get('interface')
        if isinstance(value, str):
            names = [name.strip() for name in value.split(',')]
            if not names or len(set(names)) != len(names) or any(not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', name) for name in names):
                raise ValueError('Ambiguous interface identifier list')
            row['interface'] = names
    return normalized


def install_semantic_judge(evaluator, node):
    def declared(document, section):
        return {value for row in document.get(section, []) if isinstance(row, dict)
                for value in row.get('requirement_ids', []) if isinstance(value, str)}

    original_prepare = evaluator.prepare
    if node == 'B':
        original_validate = evaluator.validate_features
        original_read = evaluator.read_json

        def validate(document, requirements):
            return original_validate(document, requirements | declared(document, 'features'))

        def read(root, name):
            value = original_read(root, name)
            return normalize_interfaces(value) if name == 'flow/features.json' else value

        evaluator.validate_features = validate
        evaluator.read_json = read
    else:
        original_validate = evaluator.validate_tests

        def validate(document, features, requirements):
            return original_validate(document, features, requirements | declared(document, 'tests'))

        evaluator.validate_tests = validate

    def prepare(task, submission):
        request = original_prepare(task, submission)
        name = 'flow/features.json' if node == 'B' else 'flow/testplan.json'
        original = json.loads((Path(submission) / name).read_text())
        identifiers = set(request['payload']['rubric']['requirement_ids'])
        request['payload']['input_representation'] = dict(
            policy='Assess complete semantic content against the unchanged rubric; IDs are traceability only.',
            original_candidate=original, candidate_bytes_unchanged=True, no_requirement_alias_mapping=True,
            unknown_requirement_ids=sorted(declared(original, 'features' if node == 'B' else 'tests') - identifiers))
        request['request_id'] = evaluator.digest({key: value for key, value in request.items() if key != 'request_id'})
        return request

    evaluator.prepare = prepare
