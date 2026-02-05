# PR Checklist

> [!IMPORTANT]
> Este checklist deve ser seguido antes de abrir qualquer Pull Request para a branch `main` ou `develop`.

## Obrigatório
- [ ] O código passou pelo `zig fmt`. Run: `zig fmt src/`.
- [ ] O build local (host) passou. Run: `zig build`.
- [ ] Os testes locais passaram. Run: `zig build test`.
- [ ] Se houver mudanças em dependências, `build.zig.zon` foi atualizado com hash.
- [ ] Se houver mudanças no Android, verifique se o build Android passa (ou use `--no-apk` se não tiver ambiente).

## Boas Práticas
- [ ] Nenhum vazamento de memória (verificado via `gpa` check nos testes).
- [ ] Documentação atualizada (se aplicável).
- [ ] Commit messages seguem o padrão (feat, fix, docs, chore).
