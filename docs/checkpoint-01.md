# Checkpoint 1 — Pipeline automático

O workflow `.github/workflows/checkpoint-01.yml` executa Ruff, pytest e cobertura nos pushes para `checkpoint-01` e `main`. Apenas um push em `main`, depois que o gate passa, segue para release e staging.

A versão é derivada dos commits desde a última tag SemVer. `feat:` incrementa MINOR, `fix:` e `perf:` incrementam PATCH, e `!` ou `BREAKING CHANGE:` incrementam MAJOR. Outros tipos de commit, como `docs:`, `ci:` e `chore:`, não criam uma versão. A primeira versão considera `1.0.0` como baseline já publicado.

Quando há uma nova versão, o pipeline constrói e publica no GHCR a tag SemVer e `sha-<hash completo do commit>`. Depois cria a release `vX.Y.Z` com notas geradas pelo GitHub. As tags SemVer não são reutilizadas: a próxima versão é calculada a partir da última tag Git.

O Compose de staging roda no runner hospedado pelo GitHub. O serviço passa pelo healthcheck HTTP em `/health`. O log `ROLLBACK_OK` comprova que o Compose voltou à imagem anterior; depois, o workflow restaura a nova versão. O runner e o ambiente de staging são temporários e encerram ao final do job.

## Evidências para a entrega

No GitHub Actions, registre a execução verde da pipeline. Nos logs, procure `SemVer:`, `Imagem publicada:`, `STAGING_HEALTHY:`, `ROLLBACK_OK:` e `STAGING_RESTORED:`. A aba Releases deve mostrar a release `vX.Y.Z` e as notas geradas.

Para criar um release, o commit integrado à `main` precisa incluir um Conventional Commit `feat:`, `fix:`, `perf:` ou um marcador de breaking change. Um commit apenas `ci:` executa os testes, mas corretamente não incrementa SemVer nem publica release.
