"""Elaborate each public parameter configuration without changing candidate bytes."""
from pathlib import Path
import re

def preflight(submission,expected):
    from model_contract import slang
    model=Path(submission)/'model/model.sv'
    try:
        if not model.is_file() or any(p.is_symlink() for p in (model,*model.parents)):raise ValueError('MODEL_FILE_MISSING')
        text=model.read_text()
        for token in re.finditer(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|`include\b',text,re.S):
            if token[0]=='`include':raise ValueError('MODEL_NOT_SELF_CONTAINED')
        parser=slang();options=parser.ast.CompilationOptions();options.topModules={'maintenance_contract'};options.defaultTimeScale=parser.TimeScale.fromString('1ns/1ps');bag=parser.Bag();bag.compilationOptions=options
        c=parser.ast.Compilation(bag);c.addSyntaxTree(parser.syntax.SyntaxTree.fromText(text,name='model.sv'))
        instances=[]
        for i,params in enumerate(expected['variants']):
            assignments=','.join('.'+k+'('+str(v)+')' for k,v in params.items())
            instances.append('dvbench_model #('+assignments+') variant'+str(i)+'();')
        c.addSyntaxTree(parser.syntax.SyntaxTree.fromText('module maintenance_contract;'+''.join(instances)+'endmodule'))
        root=c.getRoot();errors=[str(d.code) for d in c.getAllDiagnostics() if d.isError()]
        if errors:raise ValueError('MODEL_ELABORATION_FAILED: '+','.join(sorted(set(errors))))
        tops=[x for x in root.topInstances if x.definition.name=='maintenance_contract']
        if len(tops)!=1:raise ValueError('MODEL_TOP_MISSING')
        rows=[]
        for i,params in enumerate(expected['variants']):
            instance=next((x for x in tops[0].body if x.name=='variant'+str(i)),None)
            if instance is None:raise ValueError('MODEL_VARIANT_MISSING')
            ports=[]
            for port in instance.body.portList:
                t=port.type.canonicalType;dims=[]
                while t.isPackedArray or t.isUnpackedArray:
                    dims.append(dict(kind='packed' if t.isPackedArray else 'unpacked',left=t.fixedRange.left,right=t.fixedRange.right));t=t.arrayElementType.canonicalType
                ports.append(dict(name=port.name,direction=str(port.direction).split('.')[-1],width=port.type.bitstreamWidth,dimensions=dims))
            wanted=[]
            for port in expected['ports']:
                width=params[port['width']] if isinstance(port['width'],str) else port['width']
                wanted.append(dict(name=port['name'],direction=port['direction'],width=width,dimensions=[dict(kind='packed',left=width-1,right=0)] if width>1 else []))
            if sorted(ports,key=lambda x:x['name'])!=sorted(wanted,key=lambda x:x['name']):raise ValueError('MODEL_PORT_MISMATCH profile '+str(i))
            rows.append(dict(profile=i,parameters=params,ports=ports))
        return dict(status='PASS',policy='native-matrix-d044-v2',profiles=rows,parser='pyslang '+parser.__version__,scope='All ten public configurations; native widths, directions and packed index direction')
    except ImportError:return dict(status='INFRA_FAILURE',diagnostic='Native parser unavailable')
    except (ValueError,OSError,RuntimeError) as e:return dict(status='CANDIDATE_FAILURE',diagnostic=str(e))
