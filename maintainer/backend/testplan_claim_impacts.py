def apply_claim_impacts(recall, claims, policy):
    obligations = {row["obligation_id"]: row for row in recall}
    for claim in claims:
        impacts = claim.get("impacts")
        if not isinstance(impacts, list) or any(not isinstance(impact, dict) for impact in impacts):
            raise ValueError("claim impacts must be an array of objects")
        allowed = {component for issue in claim["issues"] for component in policy.get(issue, [])}
        if claim["support"] == 0 and allowed and not impacts:
            raise ValueError("incorrect behavior/method claim requires affected obligations: " + claim["id"])
        if impacts and claim["support"] != 0:
            raise ValueError("only incorrect claims can cap obligation grades")
        seen = set()
        for impact in impacts:
            identity = (impact.get("obligation_id"), impact.get("component"))
            if identity[0] not in obligations:
                raise ValueError("unknown affected obligation for claim " + claim["id"] + ": " + str(identity[0]))
            if identity[1] not in allowed:
                raise ValueError("invalid impact component for claim " + claim["id"] + ": " + str(identity[1]) +
                                 "; issues=" + str(claim["issues"]) + "; allowed=" + str(sorted(allowed)) +
                                 ". Recheck the issue classification and semantic target; a scope limitation alone uses narrow_stimulus with impacts=[], not contradiction or a checker cap.")
            if identity in seen:
                raise ValueError("duplicate impact for claim " + claim["id"] + ": " + str(identity))
            if not isinstance(impact.get("reason"), str) or not impact["reason"].strip():
                raise ValueError("claim impact requires semantic target/window reason")
            seen.add(identity)
            obligation = obligations[identity[0]]
            previous = obligation["component_grades"][identity[1]]
            obligation["component_grades"][identity[1]] = 0
            obligation.setdefault("finding_caps", []).append(dict(
                claim_id=claim["id"], component=identity[1], previous_grade=previous,
                applied_grade=0, reason=impact["reason"], provenance="incorrect claim with candidate evidence"))
            obligation.setdefault("coverage_review_reason", obligation["reason"])
            for issue in claim["issues"]:
                if identity[1] in policy.get(issue, []) and issue not in obligation["issues"]:
                    obligation["issues"].append(issue)
    for obligation in recall:
        obligation["grade"] = min(obligation["component_grades"].values())
        if obligation.get("finding_caps"):
            obligation["reason"] = "覆盖审计原判: " + obligation["coverage_review_reason"] + "；应用事实错误约束: " + "；".join(
                finding["claim_id"] + " " + finding["component"] + "=0: " + finding["reason"]
                for finding in obligation["finding_caps"])
