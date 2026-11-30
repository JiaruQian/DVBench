import gzip,json,re,sys
from pathlib import Path
def compare(events,log,task):
    observations=re.findall(r'^D_OUTPUT (\d+) ([01xz]+)$',log,re.M)
    expected=[e for e in events if e[3]]
    complete=len(observations)==len(expected) and [int(t) for t,_ in observations]==[e[0] for e in expected]
    counts=re.findall(r'^D_ISOLATED_COMPLETE observations=(\d+)$',log,re.M)
    complete=complete and counts==[str(len(expected))] and '$finish' in log
    points=0;diff=0;first=[];unknown_diagnostic_points=0
    if complete:
        for (_,actual),e in zip(observations,expected):
            t,_,_,_,gold,mask=e;assert len(actual)==len(gold)
            groups=3 if task=='dv-018' else 1;size=len(gold)//groups
            for group in range(groups):
                a=actual[group*size:(group+1)*size];g=gold[group*size:(group+1)*size];m=mask[group*size:(group+1)*size]
                mismatch=any(x!=y and z=='1' for x,y,z in zip(a,g,m))
                unknown=any(y in 'xz' and z=='1' for y,z in zip(g,m))
                points+=1;diff+=int(mismatch);unknown_diagnostic_points+=int(unknown)
                if mismatch and len(first)<10:first.append(dict(tick=t,group=group,actual=a,golden=g,mask=m))
    return dict(complete=complete,total_points=points if complete else None,different_points=diff if complete else None,first_mismatches=first,unknown_golden_diagnostic_points=unknown_diagnostic_points,point_definition='one profile output group at one declared settled observation; masked bits excluded')
request = json.loads(Path(sys.argv[1]).read_text())
events = json.loads((Path(request['trusted']) / 'events.json').read_text())
with gzip.open(Path(request['execution']) / 'simulation-console.log.gz', 'rt') as stream:
    result = compare(events, stream.read(), 'dv-018')
result['status'] = 'EVALUATED' if result['complete'] else 'INCOMPLETE'
print(json.dumps(result))
