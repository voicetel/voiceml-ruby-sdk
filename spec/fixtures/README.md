# Public contract fixture

`voiceml-openapi.json` is the public 0.9.17 API contract used for the
355-operation SDK review. It is test data, excluded from the gem. It is derived
from the canonical raw fixture (SHA-256
`34542bdb938256bdb7ccbc720de583ae6ab75a82d5ad1cf5ffc1172bb95e081d`) while
preserving the established public-base-URL substitutions: `info.contact.url`
and `servers[0].url` replace `__VOICEML_BASE_URL__` with
`https://voiceml.voicetel.com`. The resulting vendored fixture SHA-256 is
`0b93c84d395cba41e618700a8c7a356e349e991fac1acfde9f6118ab7c80ab89`.
