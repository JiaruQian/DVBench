"""Elaborate the candidate native ports at every published D017 parameter tuple."""
import copy,json
from pathlib import Path

def check_profiles(submission,cfg):
 from model_contract import slang
 try:
  parser=slang(); rows=[]
  for row in cfg:
   profile=row['parameters'];expected=row['ports']
   args=','.join('.'+k+'('+str(v)+')' for k,v in profile.items() if k not in ['profile','task'])
   options=parser.ast.CompilationOptions();options.topModules={'profile_probe'}
   options.defaultTimeScale=parser.TimeScale.fromString('1ns/1ps');bag=parser.Bag();bag.compilationOptions=options
   compilation=parser.ast.Compilation(bag)
   for text in [(Path(submission)/'model/model.sv').read_text(), 'module profile_probe; dvbench_model #('+args+') candidate(); endmodule']:
    compilation.addSyntaxTree(parser.syntax.SyntaxTree.fromText(text))
   root=compilation.getRoot()
   if any(d.isError() for d in compilation.getAllDiagnostics()):raise ValueError('Model profile elaboration failed: '+row['profile'])
   top=next(i for i in root.topInstances if i.definition.name=='profile_probe')
   inst=next(i for i in top.body if i.name=='candidate');actual=[]
   for port in inst.body.portList:
    dt=port.type.canonicalType;dims=[]
    while dt.isPackedArray or dt.isUnpackedArray:
     dims.append(dict(kind='packed' if dt.isPackedArray else 'unpacked',left=dt.fixedRange.left,right=dt.fixedRange.right));dt=dt.arrayElementType.canonicalType
    actual.append(dict(name=port.name,direction=str(port.direction).split('.')[-1],width=port.type.bitstreamWidth,dimensions=dims))
   if sorted(actual,key=lambda p:p['name'])!=expected:raise ValueError('Native port contract mismatch: '+row['profile'])
   rows.append(dict(profile=profile,ports=actual,status='PASS'))
  return dict(status='PASS',profiles=rows)
 except ImportError:return dict(status='INFRA_FAILURE',reason='Profile parser unavailable')
 except (ValueError,RuntimeError,StopIteration) as e:return dict(status='CANDIDATE_FAILURE',reason=str(e))
