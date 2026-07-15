#!/usr/bin/env bash

# ============================================================
# Instalação do ambiente de desenvolvimento
# Sistema esperado: Ubuntu 24.04 Desktop, arquitetura amd64
#
# Execute como usuário normal:
#   chmod +x instalar-ambiente.sh
#   ./instalar-ambiente.sh
# ============================================================

set -Eeuo pipefail

PHP_VERSION="8.4"
NODE_VERSION="22.22.2"
DOCKER_VERSION_PREFIX="5:29.5"
DBEAVER_VERSION="25.2.2"

USUARIO_ATUAL="${SUDO_USER:-$USER}"
HOME_USUARIO="$(getent passwd "$USUARIO_ATUAL" | cut -d: -f6)"

log() {
    echo
    echo "============================================================"
    echo "$1"
    echo "============================================================"
}

sucesso() { echo "✅ $1"; }
aviso() { echo "⚠️  $1"; }
erro() { echo "❌ $1" >&2; }

trap 'erro "Falha na linha $LINENO"' ERR

comando_existe() {
    command -v "$1" >/dev/null 2>&1
}

verificar_sistema() {
    log "Verificando o sistema"

    if [[ "$EUID" -eq 0 ]]; then
        erro "Execute este script como usuário normal, sem sudo na frente."
        exit 1
    fi

    source /etc/os-release

    if [[ "${ID:-}" != "ubuntu" ]]; then
        erro "Este script foi preparado para Ubuntu."
        exit 1
    fi

    if [[ "$(dpkg --print-architecture)" != "amd64" ]]; then
        erro "Este script foi preparado para arquitetura amd64."
        exit 1
    fi

    sudo -v
    sucesso "Sistema: ${PRETTY_NAME}"
    sucesso "Usuário: ${USUARIO_ATUAL}"
}

instalar_pacotes_basicos() {
    log "Instalando pacotes básicos"

    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        apt-transport-https \
        build-essential \
        ca-certificates \
        curl \
        git \
        gnupg \
        jq \
        lsb-release \
        software-properties-common \
        unzip \
        wget \
        xz-utils \
        zip
}

instalar_python() {
    log "Instalando Python"

    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        python3 \
        python3-dev \
        python3-pip \
        python3-venv \
        pipx

    sudo -u "$USUARIO_ATUAL" env HOME="$HOME_USUARIO" pipx ensurepath || true
    sucesso "$(python3 --version)"
}

instalar_php() {
    log "Instalando PHP ${PHP_VERSION}"

    if ! apt-cache show "php${PHP_VERSION}" >/dev/null 2>&1; then
        sudo add-apt-repository -y ppa:ondrej/php
        sudo apt-get update
    fi

    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        "php${PHP_VERSION}" \
        "php${PHP_VERSION}-bcmath" \
        "php${PHP_VERSION}-cli" \
        "php${PHP_VERSION}-common" \
        "php${PHP_VERSION}-curl" \
        "php${PHP_VERSION}-fpm" \
        "php${PHP_VERSION}-gd" \
        "php${PHP_VERSION}-intl" \
        "php${PHP_VERSION}-mbstring" \
        "php${PHP_VERSION}-mysql" \
        "php${PHP_VERSION}-opcache" \
        "php${PHP_VERSION}-pgsql" \
        "php${PHP_VERSION}-readline" \
        "php${PHP_VERSION}-soap" \
        "php${PHP_VERSION}-sqlite3" \
        "php${PHP_VERSION}-xml" \
        "php${PHP_VERSION}-xdebug" \
        "php${PHP_VERSION}-zip"

    sudo update-alternatives --set php "/usr/bin/php${PHP_VERSION}"
    sucesso "$(php --version | head -n 1)"
}

instalar_composer() {
    log "Instalando Composer"

    if comando_existe composer; then
        sucesso "Composer já instalado: $(composer --version)"
        return
    fi

    local instalador="/tmp/composer-setup.php"
    local assinatura_esperada
    local assinatura_encontrada

    assinatura_esperada="$(curl -fsSL https://composer.github.io/installer.sig)"
    curl -fsSL https://getcomposer.org/installer -o "$instalador"
    assinatura_encontrada="$(php -r "echo hash_file('sha384', '${instalador}');")"

    if [[ "$assinatura_esperada" != "$assinatura_encontrada" ]]; then
        rm -f "$instalador"
        erro "Assinatura inválida do instalador do Composer."
        exit 1
    fi

    sudo php "$instalador" --install-dir=/usr/local/bin --filename=composer
    rm -f "$instalador"
    sucesso "$(composer --version)"
}

instalar_docker() {
    log "Instalando Docker 29.5.x"

    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg |
        sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg

    source /etc/os-release

    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" |
        sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

    sudo apt-get update

    local versao_docker
    versao_docker="$(apt-cache madison docker-ce | awk '{print $3}' | grep "^${DOCKER_VERSION_PREFIX}" | head -n 1 || true)"

    if [[ -z "$versao_docker" ]]; then
        erro "Nenhuma versão Docker 29.5.x foi encontrada."
        apt-cache madison docker-ce || true
        exit 1
    fi

    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        "docker-ce=${versao_docker}" \
        "docker-ce-cli=${versao_docker}" \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin

    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USUARIO_ATUAL"

    sucesso "$(docker --version)"
    sucesso "$(docker compose version)"
    aviso "Encerre a sessão e entre novamente para usar Docker sem sudo."
}

instalar_nvm_e_node() {
    log "Instalando NVM e Node.js ${NODE_VERSION}"

    local diretorio_nvm="${HOME_USUARIO}/.nvm"

    if [[ ! -s "${diretorio_nvm}/nvm.sh" ]]; then
        sudo -u "$USUARIO_ATUAL" env HOME="$HOME_USUARIO" bash -c \
            'curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash'
    fi

    sudo -u "$USUARIO_ATUAL" env HOME="$HOME_USUARIO" NVM_DIR="$diretorio_nvm" bash -c "
        source \"${diretorio_nvm}/nvm.sh\"
        nvm install ${NODE_VERSION}
        nvm alias default ${NODE_VERSION}
        nvm use ${NODE_VERSION}
    "

    sucesso "Node.js ${NODE_VERSION} configurado como padrão."
}

instalar_postgresql() {
    log "Instalando PostgreSQL"

    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
        postgresql \
        postgresql-client \
        postgresql-contrib

    sudo systemctl disable --now postgresql || true

    sucesso "$(psql --version)"
    aviso "O servidor PostgreSQL local foi instalado, mas deixado desativado para evitar conflito com Docker."
}

instalar_dbeaver() {
    log "Instalando DBeaver ${DBEAVER_VERSION}"

    local pacote="/tmp/dbeaver-ce_${DBEAVER_VERSION}_amd64.deb"
    local url="https://dbeaver.io/files/${DBEAVER_VERSION}/dbeaver-ce_${DBEAVER_VERSION}_amd64.deb"

    if comando_existe dbeaver && dbeaver --version 2>/dev/null | grep -q "${DBEAVER_VERSION}"; then
        sucesso "DBeaver ${DBEAVER_VERSION} já está instalado."
        return
    fi

    curl -fL "$url" -o "$pacote"
    sudo apt-get install -y "$pacote"
    rm -f "$pacote"

    sucesso "DBeaver ${DBEAVER_VERSION} instalado."
}

instalar_vscode() {
    log "Instalando Visual Studio Code"

    if comando_existe code; then
        sucesso "VS Code já instalado: $(code --version | head -n 1)"
        return
    fi

    if ! comando_existe snap; then
        sudo apt-get install -y snapd
    fi

    sudo snap install code --classic
    sucesso "VS Code instalado."
}

instalar_discord() {
    log "Instalando Discord"

    if snap list discord >/dev/null 2>&1; then
        sucesso "Discord já está instalado."
        return
    fi

    sudo snap install discord
    sucesso "Discord instalado."
}

instalar_extensao_vscode() {
    local extensao="$1"

    if code --list-extensions 2>/dev/null | grep -Fxqi "$extensao"; then
        sucesso "Extensão já instalada: ${extensao}"
    else
        code --install-extension "$extensao"
        sucesso "Extensão instalada: ${extensao}"
    fi
}

instalar_extensoes_vscode() {
    log "Instalando extensões do VS Code"

    local extensoes=(
        "eamodio.gitlens"
        "waderyan.gitblame"
        "Aashish.emoji-in-git-commit"
        "ms-azuretools.vscode-containers"
        "laravel.vscode-laravel"
        "xdebug.php-debug"
        "bmewburn.vscode-intelephense-client"
        "dbaeumer.vscode-eslint"
        "vue.volar"
    )

    local extensao
    for extensao in "${extensoes[@]}"; do
        instalar_extensao_vscode "$extensao"
    done
}

configurar_git() {
    log "Configurando Git"

    git config --global init.defaultBranch main
    git config --global core.autocrlf input
    git config --global core.editor "code --wait"

    echo 'Depois configure:'
    echo 'git config --global user.name "Seu Nome"'
    echo 'git config --global user.email "seu-email@exemplo.com"'
}

mostrar_resultado() {
    log "Versões instaladas"

    php --version | head -n 1
    python3 --version
    composer --version
    docker --version
    docker compose version

    sudo -u "$USUARIO_ATUAL" env HOME="$HOME_USUARIO" NVM_DIR="${HOME_USUARIO}/.nvm" bash -c '
        source "$NVM_DIR/nvm.sh"
        node --version
        npm --version
    '

    psql --version
    git --version
    code --version | head -n 1
    dbeaver --version 2>/dev/null | head -n 1 || true

    aviso "Reinicie o computador ou encerre e abra a sessão novamente."
}

main() {
    verificar_sistema
    instalar_pacotes_basicos
    instalar_python
    instalar_php
    instalar_composer
    instalar_docker
    instalar_nvm_e_node
    instalar_postgresql
    instalar_dbeaver
    instalar_vscode
    instalar_discord
    instalar_extensoes_vscode
    configurar_git
    mostrar_resultado
}

main "$@"