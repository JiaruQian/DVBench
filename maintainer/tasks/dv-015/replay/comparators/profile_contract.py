"""Elaborate the candidate native ports at every published D017 parameter tuple."""
import copy,json
from pathlib import Path

def check_profiles(submission,cfg):
 from model_contract import slang
 try:
  parser=slang(); rows=[]
  for profile in cfg['parameter_profiles']:
   expected=copy.deepcopy(cfg['model_interface']['ports']);n=profile['N']
   scaled={'gnt_o','req_addr_i','req_i','req_wdata_i','req_wmask_i','req_write_i','rsp_error_o','rsp_rdata_o','rsp_rvalid_o'}
   for p in expected:
    if p['name'] in scaled:
     p['width']=p['width']//4*n
     dim=p['dimensions'][0]
     if dim['kind']=='unpacked':dim['right']=n-1
     else:dim['left']=n-1
   args=','.join('.'+k+'('+json.dumps(v)+')' for k,v in profile.items() if k!='profile')
   options=parser.ast.CompilationOptions();options.topModules={'profile_probe'}
   options.defaultTimeScale=parser.TimeScale.fromString('1ns/1ps');bag=parser.Bag();bag.compilationOptions=options
   compilation=parser.ast.Compilation(bag)
   for text in [(Path(submission)/'model/model.sv').read_text(), 'module profile_probe; dvbench_model #('+args+') candidate(); endmodule']:
    compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromText(text))
   root=compilation.getRoot()
   if any(d.isError() for d in compilation.getAllDiagnostics()):raise ValueError('Model profile elaboration failed: '+profile['profile'])
   top=next(i for i in root.topInstances if i.definition.name=='profile_probe')
   inst=next(i for i in top.body if i.name=='candidate');actual=[]
   for port in inst.body.portList:
    dt=port.type.canonicalType;dims=[]
    while dt.isPackedArray or dt.isUnpackedArray:
     dims.append(dict(kind='packed' if dt.isPackedArray else 'unpacked',left=dt.fixedRange.left,right=dt.fixedRange.right));dt=dt.arrayElementType.canonicalType
    actual.append(dict(name=port.name,direction=str(port.direction).split('.')[-1],width=port.type.bitstreamWidth,dimensions=dims))
   if sorted(actual,key=lambda p:p['name'])!=expected:raise ValueError('Native port contract mismatch: '+profile['profile'])
   rows.append(dict(profile=profile,ports=actual,status='PASS'))
  return dict(status='PASS',profiles=rows)
 except ImportError:return dict(status='INFRA_FAILURE',reason='Profile parser unavailable')
 except (ValueError,RuntimeError,StopIteration) as e:return dict(status='CANDIDATE_FAILURE',reason=str(e))
