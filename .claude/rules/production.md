---
paths:
  - "k8s/overlays/prod/**/*.{yaml,yml}"
---
# Production Rules
- Work read-only until approval is explicit.
- Show the complete diff and blast radius.
- Do not weaken availability (PDB, replicas) or security controls (NetworkPolicy, securityContext).
- Route changes through pull request and the pipeline.
