# Evidence

Each row links a recorded result to the file that proves it. **Pending** means that the result was recorded in the lab, but the file has not been sanitised and added here yet.

| Result | File to add | Status |
|---|---|---|
| 16/16 access tests | `01-access-tests.txt` | Pending |
| 2/2 servers reachable | `02-ansible-ping.txt` | Pending |
| 0 changes on second run | `03-idempotency.txt` | Pending |
| Drift found and repaired | `04-drift-before-after.txt` | Pending |
| Unapproved SSH blocked | `05-ssh-blocked.txt` | Pending |
| Change traced to a user | `06-ausearch.txt` | Pending |
| Service recovered from a crash | `07-crash-recovery.txt` | Pending |

## Before a file is added

1. Remove subscription, tenant, object and workspace IDs, public IP addresses, email addresses, user names, tokens and keys. Cover them with a solid box. Blur can be reversed.
2. Check the browser address bar, the tabs and the account menu in every screenshot.
3. Remove image metadata: `exiftool -all= image.png`.
4. Give the date and the tool version in the file or beside it.
