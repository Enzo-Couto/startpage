#!/usr/bin/env python3
"""Gera version.json e CHANGELOG.md a partir da lista CHANGELOG do index.html.

Para lançar uma versão nova:
  1. acrescente a versão no topo de `const CHANGELOG = [...]` no index.html;
  2. rode `python scripts/release.py`;
  3. faça o commit e o push. Quem usa a startpage verá o aviso de versão nova.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
html = open(os.path.join(ROOT, "index.html"), encoding="utf-8").read()
m = re.search(r"const CHANGELOG = (\[.*?\n\]);", html, re.S)
if not m:
    sys.exit("não achei `const CHANGELOG = [...]` no index.html")
log = json.loads(m.group(1))
version, date, _ = log[0]

with open(os.path.join(ROOT, "version.json"), "w", encoding="utf-8", newline="\n") as f:
    json.dump({"version": version, "date": date, "changelog": log}, f, ensure_ascii=False, indent=2)
    f.write("\n")

md = ["# Changelog", "", "Todas as mudanças da startpage. A mesma lista aparece no botão de novidades, ao lado da engrenagem.", ""]
for v, d, items in log:
    md += [f"## v{v} ({d})", ""] + [f"- {t}" for t in items] + [""]
with open(os.path.join(ROOT, "CHANGELOG.md"), "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(md))

print(f"v{version} ({date}): version.json e CHANGELOG.md atualizados")
