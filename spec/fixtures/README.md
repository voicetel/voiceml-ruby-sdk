# Public contract fixture

`voiceml-openapi.json` is the public 0.9.21 API contract used for the
361-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`08a01232fad6d3ee6d64f2e942b57b9b8e1de25ea8f6cac6e9dbee6640c07018`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. Non-ASCII characters use the established
`\uXXXX` JSON escapes. The resulting vendored fixture SHA-256 is
`dc90b51a09f7e524ef03901327b356a29221bc6bad7427c14e0e2e88228a5c69`.
