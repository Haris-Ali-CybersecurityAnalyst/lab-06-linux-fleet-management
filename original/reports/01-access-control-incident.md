# INC-LNX-001 - Access Control Assessment Failure

Initial result: 14/16 passed.
Affected tests: AC-002 and AC-005.

Investigation:
File ownership and ACLs permitted the intended access.
The original write-permission checks returned denials.

Corrective action:
Replaced permission queries with actual file-open
operations using Python and the Linux kernel.

Final result: 16/16 passed.
No additional filesystem privileges were required.

Root cause:
Assessment-method discrepancy confirmed.
Exact underlying utility defect remains unverified.
