from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path


POLICY = 'native-module-v1'
MODEL_RULE = ('model/model.sv 必须定义自包含 SystemVerilog 模块 `dvbench_model`；端口名、方向、'
              '位宽、索引方向及固定参数须与本题公开原生接口一致。同一文件既用于独立 D 评测，'
              '也必须实际接入候选 TB scoreboard 产生预测。只写 class/package/function 不满足要求；'
              '只能从复位、输入及其历史产生 expected，不能读取 DUT actual 产生 expected。')


def slang():
    import pyslang
    return pyslang


def interface(files, top):
    parser = slang()
    options = parser.ast.CompilationOptions()
    options.topModules = {top}
    options.defaultTimeScale = parser.TimeScale.fromString('1ns/1ps')
    bag = parser.Bag()
    bag.compilationOptions = options
    compilation = parser.ast.Compilation(bag)
    for filename in files:
        compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromText(Path(filename).read_text(), name=Path(filename).name))
    root = compilation.getRoot()
    errors = [str(item.code) for item in compilation.getAllDiagnostics() if item.isError()]
    if errors:
        details = parser.DiagnosticEngine.reportAll(compilation.sourceManager, compilation.getAllDiagnostics())
        raise ValueError('MODEL_ELABORATION_FAILED: ' + ', '.join(sorted(set(errors))) + '\n' + details)
    instances = [instance for instance in root.topInstances if instance.definition.name == top]
    if len(instances) != 1:
        raise ValueError('MODEL_MODULE_MISSING: ' + top)
    ports = []
    for port in instances[0].body.portList:
        datatype = port.type.canonicalType
        dimensions = []
        while datatype.isPackedArray or datatype.isUnpackedArray:
            dimensions.append({'kind': 'packed' if datatype.isPackedArray else 'unpacked',
                               'left': datatype.fixedRange.left, 'right': datatype.fixedRange.right})
            datatype = datatype.arrayElementType.canonicalType
        ports.append({'name': port.name, 'direction': str(port.direction).split('.')[-1],
                      'width': port.type.bitstreamWidth, 'dimensions': dimensions})
    parameters = {}
    for parameter in instances[0].body.parameters:
        if parameter.isPortParam and not parameter.isLocalParam:
            if hasattr(parameter, 'value'):
                value = parameter.value
                parameters[parameter.name] = int(value.value) if isinstance(value.value, parser.SVInt) else str(value)
            else:
                parameters[parameter.name] = str(parameter.targetType.type)
    return {'ports': sorted(ports, key=lambda item: item['name']), 'parameters': parameters,
            'parser': 'pyslang ' + parser.__version__}


def canonical_interface(expected):
    if 'variants' not in expected or all('dimensions' in port for port in expected['ports']):
        return expected
    parameters = expected.get('parameters', expected['variants'][0])
    ports = []
    for port in expected['ports']:
        width = port['width'] if isinstance(port['width'], int) else parameters.get(port['width'])
        if not isinstance(width, int) or width < 1:
            raise ValueError('MODEL_CONTRACT_INVALID: unresolved native port width')
        dimensions = port.get('dimensions', [{'kind': 'packed', 'left': width - 1, 'right': 0}] if width > 1 else [])
        ports.append(dict(name=port['name'], direction=port['direction'], width=width, dimensions=dimensions))
    return dict(expected, ports=sorted(ports, key=lambda port: port['name']), parameters=parameters)


def preflight(submission, expected):
    model = Path(submission) / 'model/model.sv'
    try:
        expected = canonical_interface(expected)
        if not model.is_file() or any(path.is_symlink() for path in (model, *model.parents)):
            raise ValueError('MODEL_FILE_MISSING: model/model.sv must be an ordinary file')
        for token in re.finditer(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|`include\b', model.read_text(), re.S):
            if token[0] == '`include':
                raise ValueError('MODEL_NOT_SELF_CONTAINED: include dependencies forbidden')
        actual = interface([model], 'dvbench_model')
        if actual['ports'] != expected['ports']:
            raise ValueError('MODEL_PORT_MISMATCH: port names, directions, widths or index directions differ from the public native interface')
        from native import parameter_value
        if any(parameter_value(actual['parameters'].get(name)) != parameter_value(value) for name, value in expected.get('parameters', {}).items()):
            raise ValueError('MODEL_PARAMETER_MISMATCH: fixed native parameter values differ')
        return {'status': 'PASS', 'policy': POLICY, 'actual': actual,
                'diagnostic': 'MODEL_CONTRACT_PASS', 'scope': 'independent parse/elaboration and native port contract; behavior and scoreboard use unassessed'}
    except ImportError:
        return {'status': 'INFRA_FAILURE', 'policy': POLICY, 'diagnostic': 'MODEL_PREFLIGHT_PARSER_UNAVAILABLE'}
    except (ValueError, OSError, RuntimeError) as error:
        return {'status': 'CANDIDATE_FAILURE', 'policy': POLICY, 'diagnostic': str(error)}


def audit_export(directory, prompt):
    directory = Path(directory)
    manifest = json.loads((directory / 'export_manifest.json').read_text())
    import hashlib
    for relative, expected in manifest['file_sha256'].items():
        filename = directory / relative
        if not filename.is_file() or filename.is_symlink() or hashlib.sha256(filename.read_bytes()).hexdigest() != expected:
            raise ValueError('Export hash mismatch: ' + relative)
    actual = {str(filename.relative_to(directory)) for filename in directory.rglob('*') if filename.is_file()}
    if actual != set(manifest['files']) | {'export_manifest.json'}:
        raise ValueError('Export contains unlisted files')
    for relative in ('instruction.md', 'public/submission_format.md', 'submission_contract.json'):
        if 'dvbench_model' not in (directory / relative).read_text():
            raise ValueError('Missing model contract in ' + relative)
    if 'dvbench_model' not in prompt:
        raise ValueError('Missing model contract in initial prompt')
    contract = json.loads((directory / 'submission_contract.json').read_text())
    if contract['model']['file'] != 'model/model.sv' or contract['model']['top'] != 'dvbench_model':
        raise ValueError('Wrong machine-readable model contract')
    return {'status': 'PASS', 'files': len(actual), 'model_top': 'dvbench_model',
            'policy': POLICY, 'visibility': manifest.get('visibility', 'whitebox')}


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--submission', type=Path, required=True)
    parser.add_argument('--contract', type=Path, required=True)
    arguments = parser.parse_args()
    print(json.dumps(preflight(arguments.submission, json.loads(arguments.contract.read_text())['model']['interface']), ensure_ascii=False))
