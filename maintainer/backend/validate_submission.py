from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path


def source_view(text, mask_strings=False):
    tokens = re.finditer(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"', text, re.S)
    pieces = []
    previous = 0
    for token in tokens:
        pieces.append(text[previous:token.start()])
        pieces.append(token[0] if token[0].startswith('"') and not mask_strings else re.sub(r'[^\n]', ' ', token[0]))
        previous = token.end()
    pieces.append(text[previous:])
    return ''.join(pieces)


def validate_include_literals(text):
    source = source_view(text)
    for token in re.finditer(r'"(?:\\.|[^"\\])*"|`include\b([^\n]*)', source):
        if token[0].startswith('`include') and not re.fullmatch(r'\s*"[^"\n]+"\s*', token[1]):
            raise ValueError('Only literal whitelisted includes accepted')


def debug_restrictions(text, config):
    from model_contract import slang
    parser = slang()
    code = source_view(text, mask_strings=True)
    if re.search(r'\b(bind|force|release|defparam|config|library)\b|\\|\$root\b|\$unit\b|``|`"', code):
        raise ValueError('DEBUG_POLICY: bind, hierarchy acceleration, escaped identifiers and macro concatenation forbidden')
    for match in re.finditer(r'(?m)^\s*`define\s+([^\n]+)', text):
        if not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*\s*', match[1]):
            raise ValueError('DEBUG_POLICY: only empty header-guard defines permitted')
    for name in re.findall(r'`([A-Za-z_][A-Za-z0-9_]*)', code):
        if name not in {'include', 'timescale', 'ifndef', 'ifdef', 'endif', 'else', 'elsif', 'define', 'undef', 'default_nettype', 'resetall'} and not name.startswith('uvm_'):
            raise ValueError('DEBUG_POLICY: unsupported preprocessing macro ' + name)
    allowed = {'display', 'write', 'strobe', 'monitor', 'monitoron', 'monitoroff', 'finish', 'fatal', 'error', 'warning', 'info',
               'time', 'realtime', 'stime', 'timeformat', 'random', 'urandom', 'urandom_range', 'srandom', 'clog2', 'bits',
               'signed', 'unsigned', 'cast', 'isunknown', 'countones', 'countbits', 'onehot', 'onehot0', 'size', 'left',
               'right', 'low', 'high', 'increment', 'dimensions', 'unpacked_dimensions', 'typename', 'itor', 'rtoi',
               'realtobits', 'bitstoreal', 'shortrealtobits', 'bitstoshortreal', 'floor', 'ceil', 'sqrt', 'pow', 'exp', 'ln',
               'log10', 'abs', 'test$plusargs', 'value$plusargs', 'sformatf', 'sformat', 'psprintf'}
    for name in re.findall(r'\$([A-Za-z_][A-Za-z0-9_$]*)', code):
        if name not in allowed:
            raise ValueError('DEBUG_POLICY: system task/function forbidden: $' + name)
    tree = parser.syntax.SyntaxTree.fromText(text)
    instances = []
    def visit(node):
        if node.kind == parser.syntax.SyntaxKind.HierarchyInstantiation and node.type.valueText == config['dut_top']:
            for instance in node.instances:
                if getattr(instance, 'decl', None) is not None:
                    instances.append(instance.decl.name.valueText)
    tree.root.visit(visit)
    return code, instances


def validate(submission, task, config, reference=False):
    if any(component.is_symlink() for component in (submission.absolute(), *submission.absolute().parents)):
        raise ValueError("submission symbolic link path forbidden")
    source_list = submission / "sources.f"
    if source_list.is_symlink() or not source_list.is_file():
        raise ValueError("sources.f required and cannot be symbolic link")
    seen = set()
    rows = source_list.read_text().splitlines()
    if not rows:
        raise ValueError("empty sources.f")
    for relative in rows:
        if relative != relative.strip() or not re.fullmatch(r"[A-Za-z0-9_./-]+\.(sv|v)", relative):
            raise ValueError("invalid source path/options/wildcards: " + repr(relative))
        parts = relative.split("/")
        if relative.startswith(("/", "-", "+")) or any(part in ("", ".", "..") for part in parts):
            raise ValueError("source is not a canonical relative path: " + relative)
        if relative in seen:
            raise ValueError("duplicate source: " + relative)
        seen.add(relative)
        path = submission / relative
        if not path.is_file():
            raise ValueError("missing source: " + relative)
    debug_sources = []
    debug_instances = []
    for path in submission.rglob("*"):
        if path.is_symlink():
            raise ValueError("symbolic links forbidden: " + str(path.relative_to(submission)))
        if path.is_file() and path.suffix.lower() in {".sv", ".svh", ".v", ".vh"} and not reference:
            text = path.read_text()
            if config.get('feedback_protocol') == 'blackbox-debug-v3':
                code, instances = debug_restrictions(text, config)
                debug_sources.append(code)
                debug_instances.extend(instances)
            stripped = source_view(text)
            policy_code = source_view(text, mask_strings=True)
            if re.search(r"\bmodule\s+(?:automatic\s+)?" + re.escape(config["dut_top"]) + r"\b", policy_code):
                raise ValueError("candidate defines fixed DUT module")
            fixed_hashes = {hashlib.sha256((task / config["rtl_root"] / relative).read_bytes()).hexdigest() for relative in config["rtl_files"]}
            if hashlib.sha256(path.read_bytes()).hexdigest() in fixed_hashes:
                raise ValueError("candidate contains fixed RTL copy")
            for token in re.finditer(r'"(?:\\.|[^"\\])*"|`include\s+"([^"]+)"', stripped):
                include = token[1]
                if include is None:
                    continue
                if include == "uvm_macros.svh":
                    continue
                include_parts = include.split("/")
                if include.startswith("/") or any(part in ("", ".", "..") for part in include_parts) or not re.fullmatch(r"[A-Za-z0-9_./-]+", include) or not (submission / include).is_file():
                    raise ValueError("include escapes candidate/whitelist: " + include)
            dpi_import = any(re.match(r'\s*"DPI', stripped[match.end():])
                for match in re.finditer(r'\bimport\b', policy_code))
            if dpi_import or re.search(r"\b(force|release)\b|\$(fopen|system|readmemh|readmemb)\b", policy_code):
                raise ValueError("forbidden hierarchy acceleration, DPI or file/OS access")
    if debug_sources:
        code = '\n'.join(debug_sources)
        ports = {port['name'] for port in config['model_interface']['ports']}
        for instance in debug_instances:
            for match in re.finditer(r'\b' + re.escape(instance) + r'\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)(\s*\.)?', code):
                if match[1] not in ports or match[2]:
                    raise ValueError('DEBUG_POLICY: DUT access limited to public native ports')
    if not reference and "model/model.sv" not in seen:
        raise ValueError("sources.f must include model/model.sv")
    if not reference and config.get('model_contract_policy') == 'native-module-v1':
        from model_contract import preflight
        checked = preflight(submission, config['model_interface'])
        if checked['status'] != 'PASS':
            raise ValueError(checked['diagnostic'])
    return rows


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--submission", type=Path, required=True)
    parser.add_argument("--task", type=Path, required=True)
    parser.add_argument("--config", type=Path, required=True)
    parser.add_argument("--reference", action="store_true")
    args = parser.parse_args()
    try:
        validate(args.submission, args.task, json.loads(args.config.read_text()), args.reference)
    except (ValueError, OSError, KeyError) as exc:
        raise SystemExit(str(exc))
