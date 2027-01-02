# Public contract fixture

`voiceml-openapi.json` is the public 0.9.25 API contract (207 paths and 366
operations). It is test data, excluded from the gem; the SDK review covers the
364 operations implemented by this SDK. It is derived from the canonical raw
fixture (SHA-256
`39ff1d105e50da0d04ead719b9fb1c06e90fe6fb63c8c2287df3b3fff280881e`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. Non-ASCII characters use the established
`\uXXXX` JSON escapes. The resulting vendored fixture SHA-256 is
`8bbf111270a6b96bef207a575af55cb628ae8202ba4e83ef6baa8f373e0970fc`. The
canonical YAML equivalent has SHA-256
`891d787202e4bfec363cc5353dc397c304063b9d56ad7afdcfd72d9721fc02b1`.
