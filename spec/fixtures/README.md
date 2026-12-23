# Public contract fixture

`voiceml-openapi.json` is the public 0.9.19 API contract used for the
355-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`a6522c9861e87cfa445d066b4669bf15bcba15aa58a0580cdf0ec21740771406`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. The resulting vendored fixture SHA-256 is
`c205ab88f6a5c0c87e91be1a92cfa1873145963c22f244277c674f076030ea00`.
