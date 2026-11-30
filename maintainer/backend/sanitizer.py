import re

PROTOCOL = 'portable-feedback-v1'

class LogSanitizer:
    def __init__(self, task, config):
        hidden_lines = set()
        hidden_identifiers = set()
        from validate_submission import source_view
        for name in config['rtl_files']:
            source = (task / config['rtl_root'] / name).read_text(errors='replace')
            hidden_lines.update(re.sub(r'\s+', '', line) for line in source.splitlines() if len(line.strip()) > 8)
            code = source_view(source, mask_strings=True)
            hidden_identifiers.update(re.findall(r'\b(?:wire|reg|logic|integer|localparam|module)\s+(?:\[[^\]]+\]\s*)?([A-Za-z_][A-Za-z0-9_]*)', code))
        hidden_identifiers -= {row['name'] for row in config['model_interface']['ports']} | {config['dut_top']}
        self.hidden_lines = hidden_lines
        self.identifiers = re.compile(r'\b(?:'+'|'.join(re.escape(x) for x in sorted(hidden_identifiers,key=len,reverse=True))+r')\b') if hidden_identifiers else None
        self.hidden_path = re.compile(r'/input/(?:rtl|deps)/')
        self.context = re.compile(r'line|\.s?v["\x27],')
        self.noise = re.compile(r'Parsing design file|Parsing included file|Back to file|Chronologic|Copyright|Compiler version|Runtime version|VCS_HOME|LM_LICENSE|SNPSLMD|license server|27020@|46128|192\.168\.|/home/EDA|^g\+\+|^gcc|^/usr/bin/ld|^/bin/', re.I)
        self.paths = re.compile(r'/(?:home|root|opt|tmp)/[^\s"\x27,;()]+')
        self.whitespace = re.compile(r'\s+')
        self.skip = 0
        self.removed = 0
    def line(self, line):
        if self.hidden_path.search(line) and not line.startswith('Error-['):
            self.skip = 4 if self.context.search(line) else 0
            self.removed += 1
            return '[hidden source context removed]\n'
        if self.skip:
            self.skip -= 1;self.removed += 1;return ''
        if self.whitespace.sub('',line) in self.hidden_lines or self.noise.search(line):
            self.removed += 1;return ''
        line=line.replace('/input/submission/','submission/')
        line=self.paths.sub('[maintainer-path]',line)
        if self.identifiers:line=self.identifiers.sub('[hidden-identifier]',line)
        return line.rstrip('\r\n')+'\n'
    def changes(self):return {'removed_lines':self.removed,'version':PROTOCOL}
