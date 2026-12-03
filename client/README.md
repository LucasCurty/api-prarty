# Client

Frontend Angular 21 do projeto **api-prartys**. O build é gerado em `../wwwroot` e
servido pela API .NET na mesma origem.

## Development server

```bash
npm start
```

Abre em `http://localhost:4200/` com hot reload. O `proxy.conf.json` encaminha
`/helth` para a API em `http://localhost:8080`.

## Building

```bash
npm run build
```

Gera o build de produção em `../wwwroot`, de onde a API .NET passa a servir o SPA.

## Code scaffolding

```bash
ng generate component component-name
```

Para a lista completa de schematics (`components`, `directives`, `pipes`, ...):

```bash
ng generate --help
```

## Additional Resources

Para mais informações sobre o Angular CLI, incluindo referências de comandos,
visite a [página oficial](https://angular.dev/tools/cli).
