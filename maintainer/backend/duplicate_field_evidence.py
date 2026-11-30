from __future__ import annotations

from evidence import digest


def resolve_exact_duplicate_fields(assessment, features):
    claims = {row["id"]:row for row in assessment["claims"]}
    provenance = []
    for field in assessment["fields"]:
        identity = (field.get("feature_id"),field.get("field"))
        target = features.get(identity[0],{}).get(identity[1])
        if not isinstance(target,str) or not target.strip():
            continue
        for claim_id in field.get("claim_ids",[]):
            claim = claims.get(claim_id)
            if claim is None or any((reference.get("feature_id"),reference.get("field"))==identity for reference in claim.get("evidence",[])):
                continue
            for reference in list(claim.get("evidence",[])):
                if reference.get("field") not in ("definition","timing","boundary"):
                    continue
                source = features.get(reference.get("feature_id"),{}).get(reference.get("field"))
                if source != target or reference.get("quote") != source:
                    continue
                claim["evidence"].append(dict(feature_id=identity[0],field=identity[1],quote=target,resolution="byte-identical complete candidate field; existing claim/grade retained"))
                provenance.append(dict(claim_id=claim_id,source=dict(feature_id=reference["feature_id"],field=reference["field"]),target=dict(feature_id=identity[0],field=identity[1]),field_sha256=digest(target)))
                break
    return provenance
