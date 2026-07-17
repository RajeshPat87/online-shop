---
paths:
  - "k8s/**/*.{yaml,yml}"
---
# Kustomize Rules
- Render with `kubectl kustomize` before recommending changes.
- Patch via overlays; never fork base manifests per environment.
- Check selectors and immutable fields (StatefulSet volumeClaimTemplates, Service clusterIP).
- Report which overlay was rendered.
