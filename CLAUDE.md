# CatracaTV

App Flutter para Google TV que controla a entrada do restaurante universitário (RU) da UFF. Identificador: `br.uff.sti.catracatv`. Por enquanto só Android; `ios/` fica guardada para o futuro.

## Antes de mexer

- O projeto está descrito em `RELATORIO_CATRACATV.md`, na raiz. Ele é **interno e fica fora do git**: se não estiver na sua pasta, peça à equipe. As "partes" citadas aqui são as dele.
- No relatório, ✅ é decidido, 💡 é proposta e ❓ é a confirmar. **Não trate 💡 nem ❓ como decisão fechada: pergunte.**
- Trabalhe **um módulo por vez**, nesta ordem: splash, tela de login, lógica de login, home, configurações, catraca. Mostre um plano curto e espere o OK antes de começar cada um.
- Não abra emulador nem gere APK: passe o roteiro de teste para a pessoa fazer. `flutter analyze` e `flutter test` podem ser rodados.
- Não invente URLs, campos nem respostas do SCTM. Se faltar informação, pergunte.

## Este repositório é público

- Nunca versione chaves, hosts, arquivos do Firebase, keystores, o relatório ou dados reais de pessoas. Em testes, use só dados fictícios.
- Hosts e chaves ficam em `lib/app/config/secrets.dart`, fora do git. Quem baixa o projeto copia o `secrets.example.dart` para lá e preenche a cópia. Valor novo: acrescente o nome nos dois arquivos (vazio no exemplo) e em `missing_secrets.dart`.
- Não descreva falhas da catraca em uso no código, em commits, issues ou PRs.
- Antes de sugerir um commit, confira tudo o que subiria.

## Arquitetura (parte 11)

GetX, sempre nesta ordem: **Provider → Repository → Service → Controller**. Injeção só por bindings.

- **Provider**: fala com o mundo externo (Hive, câmera, HTTP, Firebase).
- **Repository**: traduz os dados do provider em modelos.
- **Service**: regra de negócio. Não conhece tela.
- **Controller**: estado da tela. Não decide quem entra.

Pastas: `lib/app/config`, `lib/app/routes`, `lib/app/data` (o que é compartilhado), `lib/app/modules/<módulo>/{bindings,controller,data,services,ui}` e `lib/app/ui` (tema, foco, giro e textos, em `app_texts.dart`). Crie cada pasta só quando o módulo precisar.

O padrão de organização é o do UFF Mobile Plus. **Código em inglês, comentários em português.** Os textos das telas são em português.

## Catraca e SCTM

- Use as **mesmas funções do UFF Mobile Plus**: mesmas chamadas, parâmetros, respostas e regras, e a mesma coleção do Firebase.
- Adapte só imports, injeção, telas de TV e logs que exponham dados pessoais.
- O login é só com Google (`@id.uff.br`). O SCTM já aceita só o token do Google: `token` e `iduff_operador` vão vazios.
- Quem está operando, prazo sem internet e token: só pelo `SessionService`.
- Mudança de regra de acesso, cobrança ou registro só com aprovação. Leia antes a **parte 12** e apresente os pontos que se aplicam.

## Termos (use nas telas)

| Termo | Significado |
|---|---|
| **Debitada** | O SCTM validou e cobrou |
| **Pendente** | Salva no aparelho, fora do SCTM |
| **Registrada** | Pendente já enviada ao Firebase |

## Segurança (parte 9)

- Nunca grave em log CPF, matrícula, e-mail, token, conteúdo do QR ou endereço de foto. Vale para `print`, `debugPrint`, exceções e Crashlytics.
- Tela pública: só foto, primeiro nome e motivo genérico.
- Hive (pacote `hive_ce`) sempre cifrado, aberto pelo `HiveVault`, sem CPF nem matrícula nas chaves dos registros.
- Pendentes nunca são apagadas antes do envio.
- Só HTTPS.

## Tela de TV (parte 10)

- Tudo funciona só com setas, OK e Voltar do controle, com foco sempre visível.
- A orientação padrão é a vertical. As medidas são em pixels de uma tela com 1080 no lado menor; o `ScreenRotator` gira e ajusta a escala.
- Para saber a orientação, use `LayoutBuilder` ou `MediaQuery` dentro da tela, nunca o tamanho do painel.
- Nunca informe um resultado só pela cor: use também ícone e palavra.

## Comandos

```text
cp secrets.example.dart lib/app/config/secrets.dart   # só na primeira vez
flutter analyze
flutter test
flutter run
flutter build apk --release --target-platform android-arm,android-arm64
```

## Git

Não faça commit nem push sem pedido. Sugira a mensagem em português, no formato `tipo: descrição`.
