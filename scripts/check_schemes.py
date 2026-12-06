#!/usr/bin/env python3
"""Fail if AppCatalog.swift and project.yml disagree on URL schemes, or if there are more than 50."""
import re, sys, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
swift = (root / "Orbit/Core/AppCatalog.swift").read_text()
yml = (root / "project.yml").read_text()

in_code = set(re.findall(r'scheme:\s*"([^"]+)"', swift))
block = re.search(r"LSApplicationQueriesSchemes:\n((?:\s+-\s+\S+\n?)+)", yml)
if not block:
    sys.exit("LSApplicationQueriesSchemes not found in project.yml")
in_plist = set(re.findall(r"-\s+(\S+)", block.group(1)))

problems = []
if in_code - in_plist:
    problems.append(f"In AppCatalog.swift but missing from project.yml: {sorted(in_code - in_plist)}")
if in_plist - in_code:
    problems.append(f"In project.yml but missing from AppCatalog.swift: {sorted(in_plist - in_code)}")
if len(in_plist) > 50:
    problems.append(f"iOS honours at most 50 query schemes; found {len(in_plist)}")

ids = re.findall(r'CatalogApp\(id:\s*"([^"]+)"', swift)
if len(ids) != len(set(ids)):
    problems.append("Duplicate CatalogApp ids")

if problems:
    sys.exit("\n".join(problems))
print(f"OK: {len(in_code)} schemes consistent")
