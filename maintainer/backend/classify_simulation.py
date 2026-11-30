from __future__ import annotations

import argparse
import gzip
import json
import re
from pathlib import Path


def classify(text, exit_code):
    if re.search(r"(?i)Cannot open file[^\n]*passed as argument to \$readmem", text):
        return dict(status="INFRA_FAILURE", phase="simulation_data", exit_code=exit_code)
    if exit_code == 124:
        return dict(status="CANDIDATE_FAILURE", phase="simulation_timeout", exit_code=exit_code)
    if re.search(r"(?im)(license checkout failed|unable to checkout|no such feature|error.*(?:license|flexlm|lmgr)|command not found|error while loading shared libraries)", text):
        return dict(status="INFRA_FAILURE", phase="simulation_environment", exit_code=exit_code)
    if exit_code:
        return dict(status="CANDIDATE_FAILURE", phase="simulation", exit_code=exit_code)
    errors = re.findall(r"(?m)^UVM_(?:ERROR|FATAL)\s+[^:\n]", text)
    counts = {severity: re.findall(r"(?m)^UVM_" + severity + r"\s*:\s*(\d+)\s*$", text) for severity in ("ERROR", "FATAL")}
    if any(len(values) != 1 for values in counts.values()):
        return dict(status="CANDIDATE_FAILURE", phase="missing_uvm_summary", exit_code=0)
    if not re.search(r"(?m)^\$finish called from file .*uvm_root", text) or not re.search(r"(?m)^\s*V C S   S i m u l a t i o n   R e p o r t", text):
        return dict(status="CANDIDATE_FAILURE", phase="abnormal_termination", exit_code=0)
    completion = dict(normal_completion=True, uvm_summary_complete=True,
                      uvm_error=int(counts['ERROR'][0]), uvm_fatal=int(counts['FATAL'][0]),
                      verification_message_count=len(errors))
    if errors or any(int(value) > 0 for values in counts.values() for value in values):
        return dict(status="CANDIDATE_FAILURE", phase="verification", exit_code=0, **completion)
    completion_markers = re.findall(r"(?m)^(?:DVBench_COMPLETED\s*$|UVM_INFO[^\n]*\[[^\]\n]+\]\s+DVBench_COMPLETED\s*$)", text)
    if len(completion_markers) != 1:
        return dict(status="CANDIDATE_FAILURE", phase="incomplete", exit_code=0, **completion)
    return dict(status="PASS", phase="simulation", exit_code=0, **completion)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--log", type=Path, required=True)
    parser.add_argument("--exit-code", type=int, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.write_text(json.dumps(classify(args.log.read_text() if args.log.is_file() else "", args.exit_code)) + "\n")


def classify_file(path, exit_code):
    # Keep only classifier-relevant lines; count verification records without retaining their bodies.
    selected=[];errors=0
    infrastructure=re.compile(r"(?i)(license checkout failed|unable to checkout|no such feature|error.*(?:license|flexlm|lmgr)|command not found|error while loading shared libraries)")
    relevant=re.compile(r"^UVM_(?:ERROR|FATAL)\s*:\s*\d+\s*$|^\$finish called from file .*uvm_root|^\s*V C S   S i m u l a t i o n   R e p o r t|^(?:DVBench_COMPLETED\s*$|UVM_INFO[^\n]*\[[^\]\n]+\]\s+DVBench_COMPLETED\s*$)")
    opener = gzip.open if path.suffix == '.gz' else open
    with opener(path,'rt',errors='replace') as f:
        for line in f:
            if re.search(r"(?i)Cannot open file[^\n]*passed as argument to \$readmem", line):
                return dict(status='INFRA_FAILURE', phase='simulation_data', exit_code=exit_code)
            if infrastructure.search(line):return dict(status='INFRA_FAILURE',phase='simulation_environment',exit_code=exit_code)
            if re.match(r'^UVM_(?:ERROR|FATAL)\s+[^:\n]',line):errors+=1
            if relevant.search(line):selected.append(line)
    result=classify(''.join(selected)+('UVM_ERROR @ verification record\n' if errors else ''),exit_code)
    if 'verification_message_count' in result:result['verification_message_count']=errors
    return result
