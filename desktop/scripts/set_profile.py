#!/usr/bin/env python3
"""set_profile.py - writes the server address of a profile into config/default.json (Phase 8, D-179).

Without --url the address is read (read only) from the portal database through the saved SQLcl connection: INSTANCE_URL
and PORTAL_APP_ID of ptl_env_config, the path of the workspace and the alias of the portal application, put together as
<INSTANCE_URL>r/<workspace>/<portal alias>/login. No password is asked, read or stored.
Usage: npm run profile -- [--profile DEV|PROD] [--url https://...] [--connection NAME]
   PTL_SQLCL             the SQLcl program (default: sql)
   PTL_SQLCL_CONNECTION  the saved connection (default: TIPLERP)
Build again after a change: the profile is packed into the app.
"""
import argparse
import json
import os
import pathlib
import re
import subprocess
import sys
from urllib.parse import urlsplit

CONFIG = pathlib.Path(__file__).resolve().parent.parent / 'config/default.json'
QUERY = """set heading off
set feedback off
set pagesize 0
set linesize 1000
select 'URL=' || rtrim(i.config_value, '/') || '/r/' || lower(w.path_prefix) || '/' || lower(a.alias) || '/login'
  from ptl_env_config i
  join ptl_env_config p
    on p.config_key = 'PORTAL_APP_ID'
  join apex_applications a
    on to_char(a.application_id) = p.config_value
  join apex_workspaces w
    on w.workspace = a.workspace
 where i.config_key = 'INSTANCE_URL';
exit
"""


def read_url(connection):
    exe = os.environ.get('PTL_SQLCL', 'sql')
    r = subprocess.run([exe, '-S', '-name', connection], input=QUERY, capture_output=True, text=True, timeout=300)
    m = re.search(r'^URL=(\S+)\s*$', r.stdout, re.M)
    if not m:
        sys.exit('the address could not be read from the database; give it with --url')
    return m.group(1)


def main():
    ap = argparse.ArgumentParser(description='Write the server address of a profile.')
    ap.add_argument('--profile', default='DEV')
    ap.add_argument('--url')
    ap.add_argument('--connection', default=os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP'))
    a = ap.parse_args()
    config = json.loads(CONFIG.read_text(encoding='utf-8'))
    if a.profile not in config['profiles']:
        sys.exit('unknown profile %s (config/default.json has %s)' % (a.profile, ', '.join(config['profiles'])))
    url = a.url or read_url(a.connection)
    parts = urlsplit(url)
    if parts.scheme != 'https' or not parts.hostname or parts.username or parts.password:
        sys.exit('the address must start with https:// and hold no user name or password')
    config['profiles'][a.profile]['url'] = url
    CONFIG.write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
    print('%s = %s' % (a.profile, url))


if __name__ == '__main__':
    main()
