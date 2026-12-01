#!/usr/bin/env python3
"""Validate portal-format opportunities against the Transformar.bio contract.

The contract is the one the portal itself enforced: the Joi schemas of its
contribution form (components/forms/transformationForm/TransformationFormLogic.jsx
in the recovered frontend) and the catalogue sizes of its database (data/ of the
archive repository). A record that breaks it could not be edited in the portal.

Usage:
    python3 check_portal_format.py output/converted/            # a folder
    python3 check_portal_format.py file1.json file2.json --json  # machine-readable

ERROR  breaks the contract (wrong type, out-of-range id, missing section).
WARN   valid but suspicious: values the converter fills in by default, empty
       evidence, likely unit mistakes. A curator must look at these.
Exit code 1 if any ERROR. Standard library only.
"""
import argparse
import glob
import json
import os
import re
import sys

SECTIONS = ('basic_information', 'transformation_process', 'scalability',
            'sustainability', 'market', 'regulations')

# Catalogue sizes in the portal database (ids are 1..n)
CATALOGUES = {'id_location': 250, 'id_trl_eu': 5, 'id_source_type': 12, 'id_source_class': 38,
              'id_source_sub_class': 124, 'id_climate': 15, 'production_estimated_currency': 36,
              'economical_estimated_currency': 36}
YES_NO_IDK = {'yes', 'no', 'idk'}

# field: (kind, max length). kinds: str, list (of strings, max 256 each), num, int, bool, yn, id
CONTRACT = {
    'basic_information': {
        'producing_species_name': ('str', 256), 'common_names': ('list', None), 'biomass_class': ('class', None),
        'organic_material_name': ('str', 256), 'brief_biomass_description': ('str', 350),
        'current_uses_or_transformations': ('list', None), 'current_negative_impact': ('str', 350),
        'id_source_type': ('id', None), 'id_source_class': ('id', None), 'id_source_sub_class': ('id', None),
        'id_location': ('id', None), 'id_trl_eu': ('id', None),
    },
    'transformation_process': {
        'brief_description': ('str', 350), 'developed_technologies': ('list', None),
        'products_or_services': ('list', None), 'industrial_applications': ('list', None),
        'associated_pollutants': ('list', None), 'patents_associated': ('yn', None),
        'licenses_emitted': ('yn', None), 'free_access': ('yn', None), 'evidences': ('evidences', None),
    },
    'scalability': {
        'id_climate': ('id', None), 'technical_scalability': ('yn', None),
        'technical_scalability_challenges': ('str', None), 'required_equipment': ('list', None),
        'required_supplies': ('list', None), 'required_skills': ('list', None), 'min_value': ('num', None),
        'min_unit': ('str', 128), 'max_value': ('num', None), 'max_unit': ('str', 128),
        'logistical_scalability': ('yn', None), 'logistical_scalability_challenges': ('str', None),
        'economical_scalability': ('yn', None), 'economical_scalability_challenges': ('str', None),
        'annual_availability': ('months', None),
    },
    'sustainability': {
        'id_sustainable_development_goals': ('sdgs', None), 'contributes_species_preservation': ('str', 1024),
        'contributes_circular_economy': ('str', 1024), 'closes_productive_cycle_gap': ('bool', None),
        'replaces_materials_fossil_origin': ('bool', None), 'reduces_greenhouse_effect_gasses': ('bool', None),
    },
    'market': {
        'production_estimated_value': ('num', None), 'production_estimated_currency': ('id', None),
        'production_estimated_unit': ('str', 128), 'market_analysis': ('str', None),
        'economical_estimated_value': ('num', None), 'economical_estimated_currency': ('id', None),
        'economical_estimated_unit': ('str', 128), 'structure_costs_analysis': ('str', None),
        'referent_region_businesses': ('list', None), 'donors_financing_institutions': ('list', None),
    },
    'regulations': {k: ('str', 1024) for k in ('indigenous_people_logistics', 'permissions_access_resource',
                                               'regulations', 'certifications', 'quality_risks_standards',
                                               'waste_management')},
}


def check_field(section, field, kind, limit, v, err, warn):
    where = f'{section}.{field}'
    if v is None or v == '':
        return
    if kind == 'str':
        if not isinstance(v, str):
            err.append(f'{where}: expected text, got {type(v).__name__}')
        elif limit and len(v) > limit:
            err.append(f'{where}: {len(v)} characters, the portal allows {limit}')
    elif kind == 'list':
        if not isinstance(v, list):
            err.append(f'{where}: expected a list of texts, got {type(v).__name__}')
        else:
            for item in v:
                if not isinstance(item, str) or not item.strip():
                    err.append(f'{where}: items must be non-empty texts'); break
                if len(item) > 256:
                    err.append(f'{where}: an item has {len(item)} characters, the portal allows 256'); break
    elif kind in ('num', 'int'):
        if isinstance(v, bool) or not isinstance(v, (int, float)):
            err.append(f'{where}: expected a number, got {type(v).__name__} ({str(v)[:40]!r})')
    elif kind == 'bool':
        if not isinstance(v, bool):
            err.append(f'{where}: expected true/false, got {type(v).__name__}')
    elif kind == 'yn':
        if v not in YES_NO_IDK:
            err.append(f'{where}: expected yes / no / idk, got {str(v)[:40]!r}')
    elif kind == 'class':
        if v not in ('N', 'R', 'P'):
            err.append(f'{where}: expected N, R or P, got {v!r}')
    elif kind == 'id':
        n = CATALOGUES[field]
        if isinstance(v, bool) or not isinstance(v, int) or not 1 <= v <= n:
            err.append(f'{where}: expected an id between 1 and {n}, got {v!r}')
    elif kind == 'months':
        if isinstance(v, bool) or not isinstance(v, int) or not 0 <= v <= 4095:
            err.append(f'{where}: expected a 12-bit month field (0-4095), got {v!r}')
        elif v in (365, 360) or (v % 30 == 0 and v > 0 and v <= 360):
            warn.append(f'{where}: {v} looks like a number of days, not a month field')
        elif v == 4095:
            warn.append(f'{where}: all year — the converter default when no month was found; verify')
    elif kind == 'sdgs':
        if not isinstance(v, list) or any(isinstance(s, bool) or not isinstance(s, int) or not 1 <= s <= 17 for s in v):
            err.append(f'{where}: expected a list of SDG ids 1-17, got {str(v)[:60]}')
        elif sorted(v) == [12, 13]:
            warn.append(f'{where}: SDGs 12 and 13 — the converter default when none was detected; verify')
        elif len(v) < 2:
            warn.append(f'{where}: curation required at least two SDGs')
    elif kind == 'evidences':
        if not isinstance(v, list):
            err.append(f'{where}: expected a list'); return
        if not v:
            warn.append(f'{where}: no documentary evidence — curation required at least one')
        for i, ev in enumerate(v):
            if not isinstance(ev, dict):
                err.append(f'{where}[{i}]: expected an object'); continue
            url = ev.get('evidence_url')
            if not isinstance(url, str) or not re.match(r'https?://\S+$', url or '') or len(url) > 512:
                err.append(f'{where}[{i}].evidence_url: not a valid URL (max 512)')
            if not isinstance(ev.get('url_description', ''), str) or len(ev.get('url_description') or '') > 1024:
                err.append(f'{where}[{i}].url_description: text of up to 1024 characters expected')
            y = ev.get('publishing_year')
            if y is not None and (isinstance(y, bool) or not isinstance(y, int) or y <= 0):
                err.append(f'{where}[{i}].publishing_year: positive integer expected, got {y!r}')


def check(data):
    err, warn = [], []
    if not isinstance(data, dict):
        return ['not a JSON object'], []
    for s in SECTIONS:
        if not isinstance(data.get(s), dict):
            err.append(f'missing section {s}')
    for s, fields in CONTRACT.items():
        sec = data.get(s) or {}
        for field, (kind, limit) in fields.items():
            check_field(s, field, kind, limit, sec.get(field), err, warn)
        for extra in set(sec) - set(fields) - {'geographical_location'}:
            warn.append(f'{s}.{extra}: field not in the portal contract (ignored by the portal)')
    sc = data.get('scalability') or {}
    if sc.get('id_climate') == 5:
        warn.append('scalability.id_climate: 5 (tropical forest) is hard-coded by the converter; verify the biome')
    bi = data.get('basic_information') or {}
    if bi.get('id_location') == 1:
        warn.append('basic_information.id_location: 1 is the converter default when the country was not matched')
    return err, warn


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('paths', nargs='+')
    ap.add_argument('--json', action='store_true', help='print a JSON report')
    a = ap.parse_args()
    files = []
    for p in a.paths:
        files += sorted(glob.glob(os.path.join(p, '*.json'))) if os.path.isdir(p) else [p]
    report, n_err = [], 0
    for f in files:
        try:
            err, warn = check(json.load(open(f, encoding='utf-8')))
        except (OSError, json.JSONDecodeError) as e:
            err, warn = [f'cannot read: {e}'], []
        n_err += bool(err)
        report.append({'file': f, 'status': 'ERROR' if err else ('WARN' if warn else 'OK'), 'errors': err, 'warnings': warn})
    if a.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        for r in report:
            print(f"[{r['status']}] {r['file']}")
            for m in r['errors']:
                print(f'    ERROR {m}')
            for m in r['warnings']:
                print(f'    WARN  {m}')
        c = {k: sum(r['status'] == k for r in report) for k in ('OK', 'WARN', 'ERROR')}
        print(f"\n{len(report)} files: {c['OK']} OK, {c['WARN']} WARN, {c['ERROR']} ERROR")
    sys.exit(1 if n_err else 0)


if __name__ == '__main__':
    main()
