import importlib
import json
import os
from pathlib import Path
import shutil
import time
import urllib.parse
import urllib.request
import urllib.error

from common import REPOSITORY, inventory, save, sha
from evaluation_repairs import install_semantic_judge


def read_response(response, started, timeout):
    if 'text/event-stream' not in response.headers.get('Content-Type', ''):
        from feature_judge import read_service_json
        return read_service_json(response, started, timeout)
    event_lines = []
    total = 0
    while True:
        if time.monotonic() - started >= timeout:
            raise TimeoutError('Judge total response timeout')
        line = response.readline(2 * 1024 * 1024 + 1)
        total += len(line)
        if total > 64 * 1024 * 1024 or len(line) > 2 * 1024 * 1024:
            raise ValueError('Judge event stream exceeds limits')
        if not line or not line.strip():
            if event_lines:
                event = json.loads(b'\n'.join(event_lines))
                event_lines.clear()
                if event.get('type') == 'response.completed':
                    return event['response']
                if event.get('type') in ('response.failed', 'response.incomplete', 'error'):
                    raise ValueError('Judge stream failed or was incomplete')
            if not line:
                raise ValueError('Judge stream ended without a completed response')
        elif line.startswith(b'data:') and line[5:].strip() != b'[DONE]':
            event_lines.append(line[5:].strip())


def prepare_task(task, output, node):
    task_view = output / 'task'
    (task_view / 'tests').mkdir(parents=True)
    (task_view / 'public').mkdir()
    rubric = 'feature_rubric.json' if node == 'B' else 'testplan_rubric.json'
    shutil.copyfile(task / 'tests' / rubric, task_view / 'tests' / rubric)
    catalog = json.loads((REPOSITORY / 'catalog.json').read_text())
    public = REPOSITORY / next(row['directory'] for row in catalog if row['task_id'] == task.name) / 'public'
    shutil.copyfile(public / 'spec.md', task_view / 'public/spec.md')
    save(output / 'task-binding.json', dict(task_id=task.name, node=node,
                                          rubric_sha256=sha(task_view / 'tests' / rubric),
                                          spec_sha256=sha(task_view / 'public/spec.md')))
    return task_view


def evaluate(config, task, submission, output, node):
    frozen = inventory(submission)
    judge_config = config.get('judge', {})
    endpoint = os.environ.get(judge_config.get('url_env', 'DVBENCH_JUDGE_BASE_URL'), '').rstrip('/')
    model = os.environ.get(judge_config.get('model_env', 'DVBENCH_JUDGE_MODEL'), 'gpt-6.1-sol')
    key_env = judge_config.get('key_env', 'DVBENCH_JUDGE_API_KEY')
    if urllib.parse.urlsplit(endpoint).scheme != 'https' or not os.environ.get(key_env):
        raise ValueError('Configure the judge HTTPS endpoint and credential in the operator environment')
    output.mkdir(parents=True, exist_ok=False)
    task_view = prepare_task(task, output, node)
    module = importlib.reload(importlib.import_module('feature_judge' if node == 'B' else 'testplan_judge'))
    install_semantic_judge(module, node)

    def query(request, url, model, key_env, seed=42, response_path=None):
        started = time.monotonic()
        style = judge_config.get('api', 'responses')
        messages = [dict(role='system', content=request['system']), dict(role='user', content=json.dumps(request['payload'], ensure_ascii=False))]
        if style == 'responses':
            body = dict(model=model, instructions=request['system'], input=[dict(role='user', content=[dict(type='input_text', text=messages[1]['content'])])],
                        reasoning=dict(effort=judge_config.get('reasoning_effort', 'medium')), store=False, stream=True)
            if judge_config.get('max_output_tokens') is not None:
                body['max_output_tokens'] = judge_config['max_output_tokens']
            target = endpoint if endpoint.endswith('/responses') else endpoint + '/responses'
        elif style == 'chat-completions':
            body = dict(model=model, messages=messages, reasoning_effort=judge_config.get('reasoning_effort', 'medium'),
                        max_tokens=judge_config.get('max_output_tokens', 32768), response_format=dict(type='json_object'))
            target = endpoint if endpoint.endswith('/chat/completions') else endpoint + '/chat/completions'
        else:
            raise ValueError('Unsupported judge API')
        headers = {'Content-Type': 'application/json', 'User-Agent': 'dvbench-judge/1.0', 'Accept': 'text/event-stream' if style == 'responses' else 'application/json', 'Authorization': 'Bearer ' + os.environ[key_env]}
        invocation = urllib.request.Request(target, data=json.dumps(body).encode(), headers=headers)
        try:
            with urllib.request.urlopen(invocation, timeout=judge_config.get('timeout_seconds', 300)) as response:
                raw = read_response(response, started, judge_config.get('timeout_seconds', 300))
        except urllib.error.HTTPError as error:
            message = error.read(4096).decode(errors='replace').replace(os.environ[key_env], '[credential removed]')
            save(output / ('transport-error-' + str(time.time_ns()) + '.json'), dict(status=error.code, request_id=request['request_id'], message=message))
            error.close()
            raise
        if raw.get('model') != model:
            raise ValueError('Judge returned a different model; fallback is forbidden')
        if style == 'responses' and raw.get('reasoning', {}).get('effort') != judge_config.get('reasoning_effort', 'medium'):
            raise ValueError('Judge did not confirm the requested reasoning effort')
        if response_path:
            save(response_path, dict(request_id=request['request_id'], model=model, api=style, raw_response=raw))
        if style == 'responses':
            if raw.get('status') != 'completed':
                raise ValueError('Judge did not complete its response')
            text = ''.join(content['text'] for item in raw.get('output', []) if item.get('type') == 'message'
                           for content in item.get('content', []) if content.get('type') == 'output_text')
        else:
            choice = raw['choices'][0]
            if choice.get('finish_reason') != 'stop':
                raise ValueError('Judge response was truncated')
            text = choice['message']['content']
        receipt = dict(request_id=request['request_id'], version=request['payload'].get('version', module.VERSION),
                    model=model, actual_model=raw.get('model'), usage=raw.get('usage'),
                    seconds=time.monotonic() - started, assessment=json.loads(text))
        if node == 'C':
            receipt['raw_response'] = raw
        return receipt

    module.query = query
    if node == 'C':
        module.parse_service_receipt = lambda service: {key: value for key, value in service.items() if key != 'raw_response'}
    module.service_options = lambda url: dict(reasoning_effort=judge_config.get('reasoning_effort', 'medium'))
    result = module.run(task_view, submission, output / 'judge', url=endpoint, model=model, key_env=key_env)
    if inventory(submission) != frozen:
        raise ValueError('Frozen submission changed during judge execution')
    result['frozen_submission'] = frozen
    save(output / 'result.json', result)
    return result
