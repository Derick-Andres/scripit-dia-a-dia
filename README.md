# Configuração de Ambiente de Desenvolvimento no Ubuntu

Este repositório reúne scripts Bash para **verificar** e **preparar** um ambiente de desenvolvimento no Ubuntu 24.04 Desktop.

O objetivo é facilitar a configuração de novas máquinas, identificar quais ferramentas já estão instaladas e padronizar as versões utilizadas no ambiente de desenvolvimento.

## Scripts disponíveis

### `verifica-ambiente.sh`

Realiza uma auditoria do ambiente atual sem instalar ou remover programas.

O script verifica:

- se cada ferramenta está instalada;
- o caminho do executável encontrado;
- a versão instalada;
- o estado do serviço local do PostgreSQL;
- a instalação do Discord por comando, Snap ou Flatpak;
- extensões instaladas no VS Code;
- pacotes instalados por Snap;
- pacotes instalados por Flatpak;
- atualizações disponíveis pelo APT.

Ferramentas verificadas:

- PHP;
- Python;
- Composer;
- Docker;
- Docker Compose;
- DBeaver;
- Node.js;
- npm;
- PostgreSQL Client;
- Git;
- Visual Studio Code;
- Discord.

### `instalar-ambiente.sh`

Instala e configura o ambiente de desenvolvimento em uma máquina Ubuntu 24.04 com arquitetura `amd64`.

Versões-alvo definidas no script:

| Ferramenta | Versão ou linha utilizada |
|---|---:|
| PHP | 8.4 |
| Node.js | 22.22.2 |
| Docker Engine | 29.5.x |
| DBeaver Community | 25.2.2 |
| Python | versão disponível no Ubuntu 24.04 |
| PostgreSQL | versão disponível nos repositórios configurados |
| Composer | versão estável disponível no instalador oficial |
| VS Code | versão estável distribuída pelo Snap |
| Discord | versão estável distribuída pelo Snap |

O script também instala ferramentas básicas, como Git, Curl, Wget, Zip, Unzip, compiladores e certificados.

## Extensões do VS Code

O script de instalação configura as seguintes extensões:

| Extensão | Identificador |
|---|---|
| GitLens | `eamodio.gitlens` |
| Git Blame | `waderyan.gitblame` |
| Emoji in Git Commit | `Aashish.emoji-in-git-commit` |
| Container Tools | `ms-azuretools.vscode-containers` |
| Laravel | `laravel.vscode-laravel` |
| PHP Debug | `xdebug.php-debug` |
| PHP Intelephense | `bmewburn.vscode-intelephense-client` |
| ESLint | `dbaeumer.vscode-eslint` |
| Vue - Official | `vue.volar` |

## Requisitos

Antes de executar os scripts, a máquina deve possuir:

- Ubuntu 24.04 Desktop;
- arquitetura `amd64`/`x86_64`;
- acesso à internet;
- usuário com permissão para executar `sudo`;
- Bash.

O script de verificação pode funcionar em outras versões do Ubuntu, mas o script de instalação foi preparado especificamente para Ubuntu 24.04.

## Clonando o repositório

```bash
git clone URL_DO_REPOSITORIO.git
cd NOME_DO_REPOSITORIO
```

Substitua `URL_DO_REPOSITORIO.git` e `NOME_DO_REPOSITORIO` pelos dados reais do projeto.

## Verificando o ambiente atual

Primeiro, dê permissão de execução:

```bash
chmod +x script.sh
```

Atualize a lista local de pacotes disponíveis:

```bash
sudo apt update
```

Execute a auditoria:

```bash
./script.sh
```

O comando `sudo apt update` apenas atualiza a lista de versões disponíveis. Ele não instala atualizações.

### Salvar o resultado em um arquivo

Para guardar o relatório da máquina:

```bash
./script.sh | tee relatorio-ambiente.txt
```

O resultado será exibido no terminal e salvo em `relatorio-ambiente.txt`.

## Instalando o ambiente

Antes de executar, revise as versões definidas no início do arquivo `instalar-ambiente.sh`:

```bash
PHP_VERSION="8.4"
NODE_VERSION="22.22.2"
DOCKER_VERSION_PREFIX="5:29.5"
DBEAVER_VERSION="25.2.2"
```

Dê permissão de execução:

```bash
chmod +x instalar-ambiente.sh
```

Verifique a sintaxe do script:

```bash
bash -n instalar-ambiente.sh
```

Execute como usuário normal:

```bash
./instalar-ambiente.sh
```

Não execute o arquivo colocando `sudo` na frente:

```bash
# Não recomendado
sudo ./instalar-ambiente.sh
```

O próprio script solicita `sudo` somente nas etapas que precisam de permissão administrativa.

## O que o instalador configura

### PHP

Instala PHP 8.4 e extensões comuns para projetos Laravel:

- BCMath;
- CLI;
- cURL;
- FPM;
- GD;
- Intl;
- Mbstring;
- MySQL;
- OPcache;
- PostgreSQL;
- SOAP;
- SQLite;
- XML;
- Xdebug;
- ZIP.

O comando padrão `php` é configurado para apontar para o PHP 8.4.

### Composer

O Composer é instalado globalmente em:

```text
/usr/local/bin/composer
```

Antes da instalação, o script compara a assinatura SHA-384 do instalador.

### Docker

O script adiciona o repositório oficial do Docker e procura uma versão da linha `29.5.x`.

São instalados:

- Docker Engine;
- Docker CLI;
- containerd;
- Docker Buildx;
- Docker Compose Plugin.

O usuário atual é adicionado ao grupo `docker`. Para aplicar essa permissão, encerre a sessão e entre novamente ou reinicie o computador.

### Node.js

O Node.js é instalado por meio do NVM.

A versão definida no script é configurada como padrão:

```bash
nvm alias default 22.22.2
```

### PostgreSQL

O servidor, o cliente e os pacotes adicionais do PostgreSQL são instalados.

Para evitar conflito com bancos executados em containers Docker, o serviço local é deixado desativado:

```bash
sudo systemctl disable --now postgresql
```

Para ativá-lo posteriormente:

```bash
sudo systemctl enable --now postgresql
```

### DBeaver

O DBeaver Community é instalado por pacote `.deb` na versão definida no script.

### VS Code e Discord

O VS Code e o Discord são instalados pelo Snap.

## Verificação após a instalação

Depois de encerrar e abrir a sessão novamente, execute:

```bash
./script.sh
```

Também é possível conferir individualmente:

```bash
php --version
python3 --version
composer --version
docker --version
docker compose version
node --version
npm --version
psql --version
git --version
code --version
dbeaver --version
```

Teste o Docker:

```bash
docker run --rm hello-world
```

Liste as extensões do VS Code:

```bash
code --list-extensions --show-versions
```

## Configuração manual do Git

O instalador define a branch inicial como `main`, configura arquivos Linux com `LF` e utiliza o VS Code como editor.

Ainda é necessário informar nome e e-mail:

```bash
git config --global user.name "Seu Nome"
git config --global user.email "seu-email@exemplo.com"
```

Confira a configuração:

```bash
git config --global --list
```

## Segurança e cuidados

- Leia o script antes de executá-lo.
- Teste primeiro em uma máquina virtual ou computador sem dados importantes.
- Não execute scripts baixados da internet sem revisar seu conteúdo.
- O instalador adiciona repositórios externos e baixa arquivos da internet.
- A disponibilidade de versões antigas pode mudar nos repositórios.
- O script não cria usuários ou bancos de dados no PostgreSQL.
- O script não configura chaves SSH ou credenciais do Git.
- O script não clona projetos de trabalho.

## Estrutura sugerida do repositório

```text
.
├── README.md
├── script.sh
└── instalar-ambiente.sh
```

## Fluxo recomendado

```text
1. Executar script.sh
2. Analisar ferramentas e versões existentes
3. Revisar as versões no instalar-ambiente.sh
4. Executar instalar-ambiente.sh
5. Reiniciar ou abrir uma nova sessão
6. Executar script.sh novamente
7. Comparar o ambiente antes e depois
```

## Licença

Defina uma licença antes de distribuir ou reutilizar publicamente este projeto. Para um repositório aberto e simples, uma opção comum é a licença MIT.