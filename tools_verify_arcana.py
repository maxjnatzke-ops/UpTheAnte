#!/usr/bin/env python3
"""Static checks (no Godot needed): roster ids unique, art files exist, res:// preloads resolve."""
import re, os, sys
root = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(root, 'major_arcana.gd')).read()
ids = re.findall(r'"id": "([^"]+)"', src)
files = re.findall(r'"file": "([^"]+)"', src)
over = [o for o in re.findall(r'"art_override": "([^"]*)"', src) if o]
bad = []
if len(ids) != 22 or len(set(ids)) != 22: bad.append('roster is not 22 unique ids')
for f in files:
    if not os.path.isfile(os.path.join(root, 'Textures/Tarot/Major', f)): bad.append('missing ' + f)
for o in over:
    if not os.path.isfile(os.path.join(root, o.replace('res://', ''))): bad.append('missing ' + o)
for dp, _, fs in os.walk(root):
    for fn in fs:
        if fn.endswith('.gd'):
            for p in re.findall(r'(?:preload|load)\("(res://[^"]+)"\)', open(os.path.join(dp, fn)).read()):
                if not os.path.isfile(os.path.join(root, p.replace('res://', ''))): bad.append('%s -> %s' % (fn, p))
print('FAIL' if bad else 'OK', *bad, sep='\n  ')
sys.exit(1 if bad else 0)
