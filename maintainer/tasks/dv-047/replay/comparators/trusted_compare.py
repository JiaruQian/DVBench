"""Qualified batch021 D validity, never candidate-controlled."""
from policy import compare as policy_compare
def compare(task_id,history,candidate,trusted):
    known={t:v.replace('x','0').replace('z','0') for t,v in trusted.items()}
    if policy_compare(task_id,{},history,known)['different_points']:
        raise ValueError('Golden X/Z in defined domain; oracle unresolved')
    control=policy_compare(task_id,{},history,trusted)
    if control['different_points']:
        raise ValueError('Trusted reference replay fails qualified validity policy')
    result=policy_compare(task_id,{},history,candidate)
    result.update(status='EVALUATED',raw_different_points=sum(candidate.get(t)!=a for t,a in history['outputs']),validity_source='Immutable input history and independently qualified Golden/reference history; never candidate output')
    return result
