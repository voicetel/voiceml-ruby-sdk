# Public contract fixture

`voiceml-openapi.json` is the public 0.9.22 API contract used for the
364-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`3c3a1f2c93ff9c1ac8c3fd2fec95cdf1da0bf1ed0627dbb9bba347ac02886266`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. Non-ASCII characters use the established
`\uXXXX` JSON escapes. The resulting vendored fixture SHA-256 is
`2475aaa684b36d134e0a7fec817b881ef3a1d55ff48561fa0ebdf1d6db12624b`.
