# Public contract fixture

`voiceml-openapi.json` is the public 0.9.18 API contract used for the
355-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`fc6d20a8236c8d7811d8d9248cab55c6265654582e135c7bdc02adbe6cd5a47c`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. The resulting vendored fixture SHA-256 is
`ef341c7028efe37568ae24e171aec9a6c1df06e9ef29768dad10357c26084eb1`.
