# Public contract fixture

`voiceml-openapi.json` is the public 0.9.16 API contract used for the
355-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`7c12f4e936b6905174dfcddd998a8d61d9882e025eb0220715269d88f8e8eff1`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. The resulting vendored fixture SHA-256 is
`83f186d65a77fd566070c725fceb89ac23855bd47ebb48d4918a760928cefd2e`.
