"""Aggregate logical mutants without requiring inactive implementations to detect."""

SEEDS = (1, 7, 42)
ALL_PROFILES = 'all-profiles-all-seeds-v1'
ANY_PROFILE = 'any-profile-all-seeds-v1'
# task.json keeps immutable runtime IDs, not the renumbered public IDs.
# Public v1.0 dv-015 (SRAM) and dv-016 (width converter), respectively.
UNION_RUNTIME_IDS = frozenset(('dv-017', 'dv-018'))


def normal_completion(status):
    return bool(status.get('normal_completion') and status.get('exit_code') == 0
                and status.get('status') in ('PASS', 'CANDIDATE_FAILURE')
                and all(status[key] == 0 for key in ('compile_exit_code', 'simulation_exit_code')
                        if key in status))


def detection(status):
    return (normal_completion(status) and status.get('status') == 'CANDIDATE_FAILURE'
            and status.get('phase') == 'verification')


def aggregate_mutations(task, profiles, variants, expected_profiles=None):
    """Require a complete matrix; keep all-profile semantics for other tasks.

    Union tasks still execute every profile. All cells of a mutant must finish
    normally, and one *same* profile must detect it at every required seed.
    """
    policy = ANY_PROFILE if task['task_id'] in UNION_RUNTIME_IDS else ALL_PROFILES
    required = [p['profile'] for p in task.get('parameter_profiles', [])]
    required = required or list(expected_profiles or ('native',))
    names = [p['profile'] for p in profiles]
    profiles_complete = (bool(names) and len(names) == len(set(names))
                         and len(required) == len(set(required)) and set(names) == set(required))
    expected = {(variant, seed) for variant in variants for seed in SEEDS}
    complete = profiles_complete and all(
        len(p['cells']) == len(expected)
        and {(r['variant'], r['seed']) for r in p['cells']} == expected for p in profiles)

    golden = [[r for r in p['cells'] if r['variant'] == 'golden'] for p in profiles]
    baseline = profiles_complete and all(
        len(rows) == len(SEEDS) and {r['seed'] for r in rows} == set(SEEDS)
        and all(normal_completion(r['status']) and r['status']['status'] == 'PASS' for r in rows)
        for rows in golden)
    mutants = []
    for variant in variants:
        if variant == 'golden':
            continue
        detected_profiles = []
        all_normal = bool(complete)
        for profile in profiles:
            rows = [r for r in profile['cells'] if r['variant'] == variant]
            full = len(rows) == len(SEEDS) and {r['seed'] for r in rows} == set(SEEDS)
            all_normal = all_normal and full and all(normal_completion(r['status']) for r in rows)
            if full and all(detection(r['status']) for r in rows):
                detected_profiles.append(profile['profile'])
        detected = bool(all_normal and (bool(detected_profiles) if policy == ANY_PROFILE
                                        else len(detected_profiles) == len(required)))
        mutants.append(dict(variant=variant, raw_rejected=detected,
                            killed=bool(baseline and detected), detected_profiles=detected_profiles))
    return dict(baseline_all_seeds_pass=bool(baseline), mutant_results=mutants,
                mutation_aggregation=policy, mutation_matrix_complete=bool(complete))
