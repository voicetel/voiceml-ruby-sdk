# Public contract fixture

`voiceml-openapi.json` is the public 0.9.13 API contract used for the
350-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`ea1344b9994190cd4c3047341c7a217283b16978b6412d8f56030abd24395612`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. The resulting vendored fixture SHA-256 is
`79b6c6271105f9f098c0a331694043863eadebcf0de548618be04c15b71aba82`.
