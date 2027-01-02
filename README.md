![Tasca](docs/banner.png)

# Tasca

Chat e chamadas de voz **P2P**, feito em Rust. Os grupos vivem nos PCs dos utilizadores, sem servidores centrais.

## Como funciona

- **Cada grupo vive no PC do dono** (o anfitrião), numa base de dados SQLite local.
- **Os membros ligam-se diretamente ao anfitrião** através do [iroh](https://github.com/n0-computer/iroh). Quando não dá para ligar diretamente por causa do router, o tráfego passa por um relay, sempre encriptado de ponta a ponta.
- **A identidade é um par de chaves ed25519.** A mesma chave autentica a ligação QUIC, por isso ninguém consegue fingir ser outra pessoa.
- **Tudo o que acontece num grupo é um evento assinado** pelo autor: criar o grupo, entrar, enviar uma mensagem. Qualquer membro consegue verificar o histórico.
- **Cada membro guarda uma cópia do histórico.** Se o PC do dono desaparecer, o grupo pode ser recuperado.
- **Entra-se num grupo com um código de convite** (`tasca1...`) que o anfitrião gera.

## O que já existe

- Núcleo P2P: grupos, convites, mensagens, sincronização e histórico.
- App desktop (Tauri) para Windows e app Android.
- Chamadas de voz (Opus), com supressão de ruído (DeepFilterNet/RNNoise).
- Servidor de contas (opcional) para guardar cofres de conta e caixas de mensagens.

## Estrutura

| Pasta | O que é |
|---|---|
| `crates/tasca-core` | Núcleo: identidade, eventos assinados, SQLite, rede P2P |
| `crates/tasca-cli` | Programa de teste no terminal |
| `crates/tasca-servidor` | Servidor de contas/cofres (HTTP) |
| `crates/tasca-voz` | Áudio/voz |
| `apps/desktop` | Aplicação Tauri (Windows/Android) |
| `deploy/servidor` | Docker + Caddy para o servidor de contas |
| `site/` | Site público |

## Testar no terminal

Precisas de ter o [Rust](https://rustup.rs/) instalado.

### 1. Criar um grupo (dono)

```sh
cargo run -p tasca-cli -- --nome "A tua tasca" criar "O meu grupo"
```

O programa mostra o **código de convite** (começa por `tasca1...`) e fica à espera.

### 2. Entrar noutro terminal (membro)

```sh
cargo run -p tasca-cli -- --nome "Outra pessoa" entrar "tasca1..."
```

O que escreveres num terminal aparece no outro. Escreve `/sair` para sair.

> Cada terminal usa a sua identidade. Para usar uma identidade diferente, muda o nome ou passa `--dados caminho/da/pasta`.

## Servidor de contas (deploy)

```sh
cd deploy/servidor
cp .env.example .env   # define TASCA_DOMINIO
docker compose up -d --build
```

- O Caddy trata do HTTPS automaticamente.
- Os dados ficam no volume Docker `contas` (`/dados/contas.db`).
- Faz backups regulares (ver `deploy/servidor/backup-contas.sh`).

## Desenvolvimento

```sh
cargo fmt --all -- --check
cargo clippy -p tasca-core -p tasca-servidor -p tasca-cli -p tasca-voz --all-targets -- -D warnings
cargo test -p tasca-core -p tasca-servidor -p tasca-cli -p tasca-voz
```

## Licença

[Apache License 2.0](LICENSE). As versões publicadas até aqui com a opção MIT continuam também disponíveis nesses termos.
