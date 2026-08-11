#!/usr/bin/env python3
import os, subprocess, tempfile

password = open('/root/nextcloud/.db_root_password').read().strip()
cnf = f"""[client]
user=root
password={password}
"""
with open('/root/nextcloud/.my.cnf', 'w') as f:
    f.write(cnf)
os.chmod('/root/nextcloud/.my.cnf', 0o600)
print('WROTE /root/nextcloud/.my.cnf')
