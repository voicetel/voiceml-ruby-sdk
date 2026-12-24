# Public contract fixture

`voiceml-openapi.json` is the public 0.9.20 API contract used for the
356-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`7f67ea08224056f2c0c42935ed27a88c308690185a56cbe253c75d6408599dda`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. Non-ASCII characters use the established
`\uXXXX` JSON escapes. The resulting vendored fixture SHA-256 is
`d1db8af1c775f0d4820dc42275024baf17533f60e616cb04aa92a5752fbf0260`.
