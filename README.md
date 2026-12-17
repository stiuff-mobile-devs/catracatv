# catracatv

## Configuração

As chaves e os endereços ficam em `lib/app/config/secrets.dart`, que não vai para o git. Antes de rodar pela primeira vez, copie o modelo e preencha a cópia com os valores fornecidos pela equipe:

```text
cp secrets.example.dart lib/app/config/secrets.dart
flutter run
```

Sem essa cópia, o projeto não compila. Com ela vazia, o projeto compila e os testes rodam, mas o login não funciona.
