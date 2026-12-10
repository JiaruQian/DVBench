def compare(history,pred):
 expected=dict(history['outputs']);width=sum(p['width'] for p in history['output_ports'])
 if any(len(v)!=width or set(v)-set('01') for v in expected.values()):raise ValueError('Trusted validity includes unknown/wrong-width golden')
 bad=[{'time_ps':t,'actual':v,'prediction':pred.get(t)} for t,v in expected.items() if pred.get(t)!=v]
 # A candidate cannot create a mask by predicting X/Z; full four-state equality is used.
 return {'status':'EVALUATED','different_points':len(bad),'total_points':len(expected),'compared_bits':width*len(expected),'first_mismatch':bad[0] if bad else None,'validity_source':'Frozen maintenance sample times; dv055 public protocol independently rederived','unknown_prediction_points':sum(any(x in 'xz' for x in pred.get(t,'')) for t in expected)}

