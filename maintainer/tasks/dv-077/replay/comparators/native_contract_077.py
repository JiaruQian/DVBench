"""Private dv-077 interface adapter; not a standalone HDL security policy.

Use only with the hash-bound evaluator package and the unchanged public contract.
The caller must also apply the deployed model policy and isolated worker checks.
"""
from pathlib import Path
import re

META = {'irl_lh_meta_data': 'irl_lh_meta_type',
        'lh_ecdsa_meta_data': 'lh_ecdsa_meta_type',
        'lh_pp_meta_data': 'lh_pp_meta_type'}


def signature(expected):
    ports = []
    for port in expected['ports']:
        name = port['name']
        dtype = 'meta_package::' + META[name] if name in META else 'logic'
        dims = ''.join(f"[{d['left']}:{d['right']}]" for d in port['dimensions'])
        ports.append(('input' if port['direction'] == 'In' else 'output') +
                     ' ' + dtype + dims + ' ' + name)
    return 'module expected_native(\n' + ',\n'.join(ports) + '\n); endmodule\n'


def preflight(submission, expected, types_root, parser):
    try:
        model = Path(submission) / 'model/model.sv'
        if not model.is_file() or any(p.is_symlink() for p in (model, *model.parents)):
            raise ValueError('MODEL_FILE_MISSING')
        text = model.read_text()
        visible = re.sub(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"', ' ', text, flags=re.S)
        if re.search(r'`include\b', visible):
            raise ValueError('MODEL_NOT_SELF_CONTAINED')
        if re.search(r'\bpackage\s+(?:(?:automatic|static)\s+)?meta_package\b', visible):
            raise ValueError('MODEL_REDECLARES_EVALUATOR_PACKAGE')
        opts = parser.ast.CompilationOptions()
        opts.topModules = {'dvbench_model', 'expected_native'}
        opts.defaultTimeScale = parser.TimeScale.fromString('1ns/1ps')
        pp = parser.parsing.PreprocessorOptions()
        pp.additionalIncludePaths = [str(Path(types_root).resolve())]
        bag = parser.Bag()
        bag.compilationOptions = opts
        bag.preprocessorOptions = pp
        sm = parser.SourceManager()
        compilation = parser.ast.Compilation(bag)
        compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromFile(
            str(Path(types_root) / 'meta_package.sv'), sm, bag))
        compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromText(text, sm, name='model.sv', options=bag))
        compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromText(signature(expected), sm, name='expected.sv', options=bag))
        root = compilation.getRoot()
        diagnostics = compilation.getAllDiagnostics()
        if any(d.isError() for d in diagnostics):
            raise ValueError('MODEL_ELABORATION_FAILED: ' +
                             parser.DiagnosticEngine.reportAll(compilation.sourceManager, diagnostics))
        instances = {i.definition.name: i for i in root.topInstances}
        if 'dvbench_model' not in instances:
            raise ValueError('MODEL_MODULE_MISSING')
        actual = instances['dvbench_model'].body
        wanted = {p.name: p for p in instances['expected_native'].body.portList}
        ports = {p.name: p for p in actual.portList}
        if set(ports) != set(wanted):
            raise ValueError('MODEL_PORT_SET_MISMATCH')
        for name, port in ports.items():
            ref = wanted[name]
            if port.direction != ref.direction or not port.type.isMatching(ref.type):
                raise ValueError('MODEL_NATIVE_TYPE_MISMATCH: ' + name)
        if any(p.isPortParam and not p.isLocalParam for p in actual.parameters):
            raise ValueError('MODEL_UNPUBLISHED_PARAMETER')
        return {'status': 'PASS', 'diagnostic': 'MODEL_CONTRACT_PASS',
                'parser': 'pyslang ' + parser.__version__,
                'scope': 'Exact native ports, four-state types, nominal unpacked structs, evaluator package and no public parameters; behavior/security separate'}
    except (ValueError, OSError, RuntimeError) as error:
        return {'status': 'CANDIDATE_FAILURE', 'diagnostic': str(error)}
