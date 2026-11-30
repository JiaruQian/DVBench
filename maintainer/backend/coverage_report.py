from __future__ import annotations

import gzip
import re
import shlex
import subprocess
import tarfile
import tempfile
import time
import uuid
import xml.etree.ElementTree as ElementTree
from collections import Counter
from html import unescape
from pathlib import Path

import hashlib


def digest(data):
    return hashlib.sha256(data).hexdigest()


def stream_shape(path):
    from common import sha
    result = {'path': str(path), 'sha256': sha(path)}
    with path.open('rb') as stream:
        compressed = stream.read(2) == b'\x1f\x8b'
    opener = gzip.open if compressed else open
    counts = Counter()
    if path.suffix == '.xml':
        with opener(path, 'rb') as stream:
            for event, element in ElementTree.iterparse(stream, events=('start', 'end')):
                if event == 'start':
                    if not counts:
                        result.update(xml_root=element.tag, root_attributes=dict(element.attrib))
                    counts[element.tag] += 1
                else:
                    element.clear()
        result['element_counts'] = dict(counts)
    return result


KINDS = {'line': 'LINE', 'condition': 'COND', 'branch': 'BRANCH', 'toggle': 'TOGGLE'}
HISTORICAL_HEADERS = {'FSM'}


def clean(value):
    return unescape(re.sub(r'<[^>]*>', ' ', value)).strip()


def table_rows(content):
    result = []
    for attributes, body in re.findall(r'<tr\b([^>]*)>(.*?)</tr>', content, re.S | re.I):
        cells = re.findall(r'<t[dh]\b[^>]*>(.*?)</t[dh]>', body, re.S | re.I)
        if cells:
            result.append((dict(re.findall(r'([\w-]+)="([^"]*)"', attributes)), [clean(cell) for cell in cells], body))
    return result


def hierarchy(report, page='hierarchy.html', prefix='', ancestors=()):
    if not re.fullmatch(r'hierarchy[0-9]*\.html', page) or page in ancestors:
        raise ValueError('Invalid or cyclic URG hierarchy page: ' + page)
    path = report / page
    content = path.read_text()
    content = content.split('id="hierarchyTable"', 1)[1].split('</table>', 1)[0]
    rows = table_rows(content)
    headers = rows[0][1]
    if 'colspan=2' in rows[0][2] or 'colspan="2"' in rows[0][2]:
        expanded = []
        for header in headers:
            expanded.append(header)
            if header in set(KINDS.values()) | HISTORICAL_HEADERS:
                expanded.append(header + '_RATIO')
        headers = expanded
    known = {'hierarchyTable_root': prefix}
    result = []
    pending = list(rows[1:])
    while pending:
        remaining = []
        for attributes, cells, body in pending:
            identity = attributes.get('data-tt-id')
            if not identity or identity == 'hierarchyTable_root':
                continue
            parent = attributes.get('data-tt-parent-id')
            if parent not in known:
                remaining.append((attributes, cells, body))
                continue
            name = cells[0].strip()
            scope = known[parent] + '.' + name if known[parent] else name
            known[identity] = scope
            link = re.search(r'href="([^"#]+)(?:#[^"]*)?"', body)
            target = link[1] if link else None
            if target and re.fullmatch(r'hierarchy[0-9]+\.html', target):
                result.extend(hierarchy(report, target, known[parent], (*ancestors, page)))
            else:
                result.append({'scope': scope, 'values': dict(zip(headers, cells)), 'page': target,
                               'hierarchy_page': page})
        if len(remaining) == len(pending):
            raise ValueError('Unresolved URG hierarchy parents')
        pending = remaining
    return result


def resources(path):
    if not path.is_file():
        return {'status': 'NOT_COLLECTED', 'reason': 'resource file absent', 'path': str(path)}
    text = path.read_text(errors='replace')
    values = {'status': 'MEASURED', 'path': str(path), 'sha256': digest(path.read_bytes())}
    for name, expression in [('user_cpu_seconds', r'User time \(seconds\):\s*([\d.]+)'),
                              ('system_cpu_seconds', r'System time \(seconds\):\s*([\d.]+)'),
                              ('max_rss_kib', r'Maximum resident set size \(kbytes\):\s*(\d+)')]:
        match = re.search(expression, text)
        values[name] = float(match[1]) if match else None
    elapsed = re.search(r'Elapsed \(wall clock\) time \(h:mm:ss or m:ss\):\s*([\d:.]+)', text)
    values['wall_seconds'] = None
    if elapsed:
        seconds = 0
        for component in elapsed[1].split(':'):
            seconds = seconds * 60 + float(component)
        values['wall_seconds'] = seconds
    missing = [name for name in ('user_cpu_seconds', 'system_cpu_seconds', 'max_rss_kib', 'wall_seconds') if values.get(name) is None]
    if missing:
        values['status'] = 'NOT_COLLECTED' if len(missing) == 4 else 'PARTIAL'
        values['reason'] = 'Resource record is incomplete, for example after external termination'
        values['missing_fields'] = missing
    return values


def module_name(report, page):
    if not re.fullmatch(r'mod[0-9_]+\.html', page):
        return None
    content = (report / page).read_text()
    title = re.search(r'<span class=["\']?titlename["\']?>Module\s*:\s*(.*?)</span>', content, re.S)
    if not title:
        parent = re.search(r'<a href="(mod\d+\.html)"[^>]*>\s*Go back</a>', content)
        if parent:
            content = (report / parent[1]).read_text()
            title = re.search(r'<span class=["\']?titlename["\']?>Module\s*:\s*(.*?)</span>', content, re.S)
    return clean(title[1]) if title else None


def unavailable(status, reason, evidence=None):
    return {kind: {'status': status, 'value': None, 'covered': None, 'total': None,
                   'reason': reason, 'evidence': evidence or []} for kind in KINDS}


def parse(report, scope, dut_top=None, instrumented=True, database=None):
    evidence = [{'path': str(path), 'sha256': digest(path.read_bytes())}
                for path in [*sorted(report.glob('hierarchy*.html')), report.parent / 'urg.log'] if path.is_file()]
    if not (report / 'hierarchy.html').is_file():
        return {'status': 'PARSE_ERROR', 'scope': scope, 'metrics': unavailable('PARSE_ERROR', 'Missing URG instance hierarchy', evidence)}
    try:
        instances = hierarchy(report)
        matches = [row for row in instances if row['scope'] == scope]
        if len(matches) != 1:
            raise ValueError('DUT scope absent or ambiguous: ' + scope)
        selected = matches[0]
        children = [row for row in instances if row['scope'] == scope or row['scope'].startswith(scope + '.')]
        if dut_top and selected['page']:
            if module_name(report, selected['page']) != dut_top:
                raise ValueError('Selected instance DUT type mismatch: expected ' + dut_top)
        enabled = set(KINDS)
        continuous_lines = database is None
        if database:
            configuration = database / 'snps/coverage/db/auxiliary/vcmArguments.xml'
            if not configuration.is_file():
                enabled = set()
            else:
                data = configuration.read_bytes()
                data = gzip.decompress(data) if data[:2] == b'\x1f\x8b' else data
                options = data.decode(errors='replace')
                continuous_lines = bool(re.search(r'-cm_line\s+contassign\b', options))
                enabled = {kind for kind in KINDS if '-cm ' + {'condition': 'cond', 'toggle': 'tgl'}.get(kind, kind) in options}
                evidence.append({'path': str(configuration), 'sha256': digest(configuration.read_bytes())})
        metrics = {}
        for kind, header in KINDS.items():
            if not instrumented or kind not in enabled:
                metrics[kind] = unavailable('NOT_INSTRUMENTED', 'VDB does not confirm this instrumentation option', evidence)[kind]
                continue
            if kind == 'line' and not continuous_lines:
                metrics[kind] = unavailable('INSTRUMENTATION_INCOMPLETE', 'VDB does not confirm -cm_line contassign required by four-metrics-contassign-v1; recompile all tasks before averaging', evidence)[kind]
                continue
            if header not in selected['values']:
                metrics[kind] = unavailable('PARSE_ERROR', 'URG metric column absent', evidence)[kind]
                continue
            value = selected['values'][header] + ' ' + selected['values'].get(header + '_RATIO', '')
            ratio = re.search(r'(\d+)\s*/\s*(\d+)', value)
            counts = (int(ratio[1]), int(ratio[2])) if ratio else (None, None)
            if ratio and counts[0] > counts[1]:
                raise ValueError('Invalid covered/total counts in ' + kind)
            number = re.search(r'(?<![\d/])\b\d+(?:\.\d+)?', value)
            if number and counts[1] is not None and counts[1] > 0:
                percent = float(number[0])
                if not 0 <= percent <= 100:
                    raise ValueError('Invalid percentage in ' + kind)
                metrics[kind] = {'status': 'MEASURED', 'value': percent, 'covered': counts[0], 'total': counts[1],
                                 'fraction': counts[0] / counts[1] if counts[1] else None,
                                 'percentage_exact': 100 * counts[0] / counts[1] if counts[1] else None,
                                 'reason': 'URG instance subtree; one aggregate row, descendants are not summed',
                                 'denominator_status': 'TOOL_REPORTED' if ratio else 'UNAVAILABLE_IN_REPORT', 'evidence': evidence}
            else:
                shapes = []
                if database:
                    prefix = {'condition': 'cond', 'toggle': 'tgl'}.get(kind, kind)
                    for filename in (database / 'snps/coverage/db/shape').glob(prefix + '*'):
                        shapes.append(stream_shape(filename))
                warning_text = (report.parent / 'urg.log').read_text(errors='replace') if (report.parent / 'urg.log').is_file() else ''
                warnings = re.findall(r'Warning-\[UCAPI-SNF\].*?(?=\n\n|\Z)', warning_text, re.S)
                metrics[kind] = {'status': 'NOT_APPLICABLE' if counts[1] == 0 else 'NO_SHAPE',
                                 'value': None, 'covered': counts[0], 'total': counts[1],
                                 'reason': 'Zero denominator reported by URG' if counts[1] == 0 else 'No statistic object reported in confirmed DUT subtree; instrumentation and shape evidence retained. This does not establish mathematical non-applicability.',
                                 'shape_warnings': [warning for warning in warnings if {'condition': 'Cond', 'toggle': 'Toggle'}.get(kind, kind.title()) in warning],
                                 'evidence': evidence + shapes}
        errors = any(metric['status'] not in ('MEASURED', 'NO_SHAPE', 'NOT_APPLICABLE') for metric in metrics.values())
        return {'status': 'PARSE_ERROR' if errors else 'MEASURED', 'scope': scope,
                'scope_rule': 'exact instance and complete descendants; no module-row averaging or instance deduplication',
                'instances': children, 'excluded_instances': [row['scope'] for row in instances if row not in children],
                'metrics': metrics}
    except (ValueError, IndexError, OSError, ElementTree.ParseError) as error:
        return {'status': 'PARSE_ERROR', 'scope': scope, 'metrics': unavailable('PARSE_ERROR', str(error), evidence)}
