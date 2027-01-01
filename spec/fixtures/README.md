# Public contract fixture

`voiceml-openapi.json` is the public 0.9.24 API contract (207 paths and 366
operations). It is test data, excluded from the gem; the SDK review covers the
364 operations implemented by this SDK. It is vendored byte-for-byte from the
canonical raw fixture (SHA-256
`1b13ef740d5339fbc88f347c3b9e45e3645651fa9f03b093f019736fdc95472d`),
including its `__VOICEML_BASE_URL__` placeholders and JSON escaping. The
canonical YAML equivalent has SHA-256
`aef2d9858456381e726ab8d5f24386ab0671039efdc06a263770b272042bbe9b`.
