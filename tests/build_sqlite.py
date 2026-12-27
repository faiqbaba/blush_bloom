"""Builds database/test.sqlite from blush_bloom.sql (used only for automated local testing without MySQL)."""
import re, sqlite3, os
root = os.path.join(os.path.dirname(__file__), '..')
def clean(sql):
    out = []
    for stmt in re.split(r';\s*\n', sql):
        s = stmt.strip()
        if not s or re.match(r'(CREATE DATABASE|USE |SET FOREIGN|DROP TABLE)', s, re.I) or s.startswith('--') and '\n' not in s: continue
        s = re.sub(r'^--.*$', '', s, flags=re.M).strip()
        if not s or re.match(r'(CREATE DATABASE|USE |SET FOREIGN|DROP TABLE)', s, re.I): continue
        s = s.replace('INT AUTO_INCREMENT PRIMARY KEY', 'INTEGER PRIMARY KEY AUTOINCREMENT')
        s = re.sub(r'\bTINYINT\b', 'INTEGER', s)
        out.append(s)
    return out
p = os.path.join(root, 'database', 'test.sqlite')
if os.path.exists(p): os.remove(p)
c = sqlite3.connect(p); c.execute('PRAGMA foreign_keys=ON')
for f in ('blush_bloom.sql',):
    for s in clean(open(os.path.join(root, 'database', f)).read()): c.execute(s)
c.commit(); print({t: c.execute(f'select count(*) from {t}').fetchone()[0] for t in ('users','appointments','invoices','payments','commissions','shifts')})
