#!/usr/bin/env python3
"""Controlla che ogni carattere usato nei testi del gioco esista nei font (niente quadratini).

Uso: python3 tools/controlla_glifi.py
Legge le stringhe di scripts/*.gd e della pagina dei telefoni e le confronta con i font del gioco
(Montserrat per i titoli, Barlow e Barlow Condensed per i testi); aggiunge i nomi delle carte. Esce con errore se manca qualcosa.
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
D = __import__('json').load(open(R + '/assets/dati/carte.json', encoding='utf-8'))
for m in D['mutazioni']:
    testi += [m['n'], m['A']['n'], m['B']['n']]
testi += [e['n'] for e in D['eventi']] + [b['n'] for b in D.get('biosfera', [])]
testi += [x['n'] for x in D.get('riserve', {}).get('strisce', [])] + D.get('riserve', {}).get('livelli', [])
caratteri = set(''.join(testi)) - set('\n\t\r')
errori = 0
for font in ['Montserrat-ExtraBold.ttf', 'Montserrat-Black.ttf', 'Barlow-Medium.ttf', 'Barlow-SemiBold.ttf', 'Barlow-Bold.ttf', 'BarlowCondensed-Medium.ttf', 'BarlowCondensed-SemiBold.ttf', 'BarlowCondensed-Bold.ttf']:
    cmap = TTFont(R + '/assets/font/' + font).getBestCmap()
    manca = sorted(ch for ch in caratteri if ord(ch) not in cmap and ord(ch) > 31)
    if manca:
        print(f'{font}: mancano {"".join(manca)!r} ' + ' '.join(f'U+{ord(c):04X}' for c in manca))
        errori += 1
    else:
        print(f'{font}: tutti i {len(caratteri)} caratteri presenti')
sys.exit(1 if errori else 0)
