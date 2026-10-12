## Alpine base image patched version of official alpine image

Image architecture: `amd64`, `arm/v7`, `arm64`

### How to build

```make build```

or multi arch build:

```make multiarch```


## Trivi scan

```
trivy image lapierre/alpine:3
2026-10-12T13:00:24+02:00	INFO	[vuln] Vulnerability scanning is enabled
2026-10-12T13:00:24+02:00	INFO	[secret] Secret scanning is enabled
2026-10-12T13:00:24+02:00	INFO	[secret] If your scanning is slow, please try '--scanners vuln' to disable secret scanning
2026-10-12T13:00:24+02:00	INFO	[secret] Please see https://trivy.dev/docs/v0.75/guide/scanner/secret#recommendation for faster secret detection
2026-10-12T13:00:24+02:00	INFO	Detected OS	family="alpine" version="3.24.2"
2026-10-12T13:00:24+02:00	INFO	[alpine] Detecting vulnerabilities...	os_version="3.24" repository="3.24" pkg_num=18
2026-10-12T13:00:24+02:00	INFO	Number of language-specific files	num=0

Report Summary

┌───────────────────────────────────┬────────┬─────────────────┬─────────┐
│              Target               │  Type  │ Vulnerabilities │ Secrets │
├───────────────────────────────────┼────────┼─────────────────┼─────────┤
│ lapierre/alpine:3 (alpine 3.24.2) │ alpine │        0        │    -    │
└───────────────────────────────────┴────────┴─────────────────┴─────────┘
Legend:
- '-': Not scanned
- '0': Clean (no security findings detected)
```

