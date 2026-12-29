#!/usr/bin/env python3
"""Controlla che ogni carattere usato nei testi del gioco esista nei font (niente quadratini).

Uso: python3 tools/controlla_glifi.py
Legge le stringhe di scripts/*.gd e della pagina dei telefoni e le confronta con Skranji (titoli)
e Alegreya Sans (testi); aggiunge i testi delle carte. Esce con errore se manca qualcosa.
"""
import glob, os, re, sys
from fontTools.ttLib import TTFont

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
testi = []
for f in glob.glob(R + '/scripts/*.gd'):
    src = open(f, encoding='utf-8').read()
    src = '\n'.join(l for l in src.splitlines() if not l.strip().startswith('#'))
    testi += [t.replace('\\n', ' ').replace('\\"', '"') for t in re.findall(r'"((?:[^"\\]|\\.)*)"', src)]
for f in [R + '/web/js/telefono.js', R + '/web/shell.html', R + '/web/telefono.html']:
    src = open(f, encoding='utf-8').read()
    src = re.sub(r'(?m)^\s*//[^\n]*', '', src)
    src = re.sub(r'<style>.*?</style>', '', src, flags=re.S)
    src = re.sub(r'<script.*?</script>', '', src, flags=re.S) if f.endswith('.html') else src
    testi += re.findall(r"'((?:[^'\\]|\\.)*)'", src)
    testi += re.findall(r'`([^`]*)`', src, re.S)
    testi += re.findall(r'>([^<>{}]+)<', src)
testi += [x for c in __import__('json').load(open(R + '/assets/dati/testi.json', encoding='utf-8')) for x in [c[0]] + c[1]]
caratteri = set(''.join(testi)) - set('\n\t\r')
errori = 0
for font in ['Skranji_700.ttf', 'AlegreyaSans_500.ttf', 'AlegreyaSans_700.ttf', 'AlegreyaSans_800.ttf', 'AlegreyaSans_500i.ttf']:
    cmap = TTFont(R + '/assets/font/' + font).getBestCmap()
    manca = sorted(ch for ch in caratteri if ord(ch) not in cmap and ord(ch) > 31)
    if manca:
        print(f'{font}: mancano {"".join(manca)!r} ' + ' '.join(f'U+{ord(c):04X}' for c in manca))
        errori += 1
    else:
        print(f'{font}: tutti i {len(caratteri)} caratteri presenti')
sys.exit(1 if errori else 0)
