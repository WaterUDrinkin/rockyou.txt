# Detection Rules (Sigma)

Starter Sigma rules for common Windows attack behavior. Each rule maps to MITRE ATT&CK.

## Rules

| File | Detects | ATT&CK | Level |
|---|---|---|---|
| `win_brute_force_failed_logons.yml` | 10+ failed logons from one IP in 5 min | T1110 | medium |
| `win_susp_encoded_powershell.yml` | PowerShell with encoded command | T1059.001, T1027 | medium |
| `win_office_spawns_shell.yml` | Office app starts a shell or script host | T1204.002, T1059 | high |
| `win_security_log_cleared.yml` | Security log cleared, or `wevtutil cl` | T1070.001 | high |
| `win_user_added_to_local_admins.yml` | Member added to local Administrators | T1098 | medium |
| `win_lsass_memory_access.yml` | Process reads LSASS memory (Sysmon Event 10) | T1003.001 | high |

## Log sources needed

- **Windows Security log:** Events 4625, 4732, 1102.
- **Process creation logs:** Sysmon Event 1 or Security Event 4688 with command line.
- **Sysmon Event 10:** Needed for the LSASS rule.

## Test the rules

- Install the tool: `pip install sigma-cli pysigma-backend-splunk`
- Convert to Splunk: `sigma convert -t splunk -p splunk_windows --without-pipeline rules/`
- Swap `splunk` for another backend to target a different SIEM.

## Tuning

- Run each rule in alert-only mode first.
- Add known-good tools to the `filter` or `falsepositives` notes.
- Review hits weekly and adjust thresholds.

## Status

- All rules are `experimental`. They parse and convert in sigma-cli.
- They are not yet tested against real attack logs.

## References

- Sigma rule spec: https://github.com/SigmaHQ/sigma-specification
- Sigma community rules: https://github.com/SigmaHQ/sigma
- MITRE ATT&CK: https://attack.mitre.org
