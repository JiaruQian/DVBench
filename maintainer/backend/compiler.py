import re


def coverage_source(data):
    return re.sub(rb'(?im)^[ \t]*//[^\n]*(?:VCS|synopsys)\s+coverage\s+(?:exclude_file|off|on)[^\n]*$', b'', data)


def defines(config):
    return {
        'dv-083': ['CFG_DCACHE_ENABLED', 'CFG_DCACHE_BASE_ADDRESS=0', "CFG_DCACHE_LIMIT=32'h0fffffff"],
        'dv-088': ['VLIB_BYPASS_POWER_CG', 'PRAND_OFF'],
        'dv-093': ['FPGA', 'NO_PLI', 'PRAND_OFF'],
    }.get(config['task_id'], [])


def flags(config):
    result = ['+define+' + value for value in defines(config)]
    if config['task_id'] == 'dv-031':
        result += ['-cm_libs', 'yv+celldefine']
    return result
