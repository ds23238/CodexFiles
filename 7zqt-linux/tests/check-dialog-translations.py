#!/usr/bin/env python3
"""Compare text inventories from actual EN/DE dialogs; reject residual English UI."""
import json
from pathlib import Path
import re
import sys

EXPECTED = {
 'compress-7z','compress-zip','compress-tar','compression-options','extract','progress',
 'hash-methods','hash-results','password','overwrite','memory','split','link','benchmark',
 *(f'fm-options-{i}' for i in range(5)), 'fm-properties','fm-copy','fm-move','fm-rename',
 'fm-create-folder','fm-create-file','fm-select','fm-deselect','fm-delete','fm-comment',
 'fm-main','fm-about','fm-history','fm-property-value','browse-archive','browse-extract','browse-editor'
}
TECHNICAL = {
 '7-Zip','7-Zip Qt','CRC','Benchmark','Details','Standard','OK','Name','Editor','iNode','Pause','&Pause','meld','$VISUAL / $EDITOR',
 '7z','zip','tar','wim','xz','bzip2','gzip','LZMA','LZMA2','BZip2','PPMd','Deflate','Deflate64',
 'AES-256','ZipCrypto','GNU','POSIX','MD5','CRC-32','CRC-64','XXH64','SHA-1','SHA-256',
 'SHA-384','SHA-512','SHA3-256','BLAKE2sp','existing.txt','new.txt','sample.txt',
}
BANNED = ('checksum for data','checksum for streams','Current target:','Symbolic link',
 'Split file:','File: ','Type: ','Mask:','Non-solid','All (*)', 'Stop for restart','ERROR: ')

def technical(text, identifiers):
    if text.replace('&','').lstrip('* ').strip() in TECHNICAL or text in identifiers or text.startswith('/'):
        return True
    if text.startswith('<b>7-Zip ') and 'https://www.7-zip.org/' in text:
        return True
    if re.fullmatch(r'\d+ - (Normal|Maximum|Ultra)', text):
        return True
    if re.fullmatch(r'\d+[KMGT] - (BD|FAT|DVD(?: DL)?|CD)',text):
        return True
    if re.fullmatch(r'\d+ s',text):
        return True
    numbers=re.sub(r'(?:[KMGT]i?B|[KMGT])','',text)
    if not re.search(r'[A-Za-z]',numbers):
        return True
    if any(text.startswith(fmt+' (*') for fmt in ('7z','zip','tar','wim','xz','bzip2','gzip')):
        return True
    return False

def check(en_path,de_path):
    english={d['dialog']:d for d in json.loads(Path(en_path).read_text())}
    german={d['dialog']:d for d in json.loads(Path(de_path).read_text())}
    findings=[]
    if set(english)!=EXPECTED or set(german)!=EXPECTED:
        findings.append({'coverage':{'expected':sorted(EXPECTED),'en':sorted(english),'de':sorted(german)}})
    for name,dialog in german.items():
        identifiers=set(dialog.get('language_identifiers',[])) | set(dialog.get('hardware_identifiers',[]))
        for text in dialog['texts']:
            if any(phrase in text for phrase in BANNED) and text not in identifiers:
                findings.append({'dialog':name,'english_fragment':text})
        for text in set(dialog['texts']) & set(english.get(name,{}).get('texts',[])):
            if not technical(text,identifiers):
                findings.append({'dialog':name,'unchanged_english':text})
    required={
      'hash-results':{'Ordner','Dateien','Größe','Eigenschaft','Wert'},
      'hash-methods':{'Alle (*)','Prüfsummenverfahren:'},
      'link':{'Aktuelles Ziel:','Symbolische Verknüpfung'},
      'benchmark':{'Schließen'},
      'fm-copy':{'Kopieren nach','Zielordner:'},
      'fm-move':{'Verschieben nach','Zielordner:'},
      'fm-about':{'Internetseite'},
    }
    for name,labels in required.items():
        actual={t.replace('&','') for t in german.get(name,{}).get('texts',[])}
        if labels-actual:findings.append({'dialog':name,'missing_german_labels':sorted(labels-actual)})
    result={'dialog_views_per_language':len(EXPECTED),'languages':['en','de'],'findings':findings,'status':'FAIL' if findings else 'PASS'}
    print(json.dumps(result,ensure_ascii=False,indent=2))
    return bool(findings)

if __name__=='__main__':
    sys.exit(check(*sys.argv[1:]))
