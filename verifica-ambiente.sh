#!/usr/bin/env bash

echo "========================================"
echo " VERIFICAÇÃO DO AMBIENTE DE DESENVOLVIMENTO"
echo "========================================"
echo

verificar_comando() {
    nome="$1"
    comando="$2"
    comando_versao="$3"

    echo "----------------------------------------"
    echo "Ferramenta: $nome"

    if command -v "$comando" >/dev/null 2>&1; then
        caminho=$(command -v "$comando")
        versao=$(eval "$comando_versao" 2>/dev/null | head -n 1)

        echo "Status: instalada"
        echo "Caminho: $caminho"
        echo "Versão: $versao"
    else
        echo "Status: não instalada"
    fi
}

echo "PROGRAMAS PRINCIPAIS"
echo

verificar_comando "PHP" "php" "php --version"
verificar_comando "Python" "python3" "python3 --version"
verificar_comando "Composer" "composer" "composer --version"
verificar_comando "Docker" "docker" "docker --version"
verificar_comando "Docker Compose" "docker" "docker compose version"
verificar_comando "DBeaver" "dbeaver" "dbeaver --version"
verificar_comando "Node.js" "node" "node --version"
verificar_comando "npm" "npm" "npm --version"
verificar_comando "PostgreSQL Client" "psql" "psql --version"
verificar_comando "Git" "git" "git --version"
verificar_comando "VS Code" "code" "code --version"

echo
echo "========================================"
echo " SERVIDOR POSTGRESQL"
echo "========================================"

if command -v systemctl >/dev/null 2>&1; then
    if systemctl list-unit-files postgresql.service >/dev/null 2>&1; then
        echo "PostgreSQL está instalado como serviço."

        if systemctl is-active --quiet postgresql; then
            echo "Status do serviço: ativo"
        else
            echo "Status do serviço: inativo"
        fi
    else
        echo "Servidor PostgreSQL não foi encontrado como serviço."
    fi
fi

echo
echo "========================================"
echo " DISCORD"
echo "========================================"

if command -v discord >/dev/null 2>&1; then
    echo "Discord está instalado."
    echo "Caminho: $(command -v discord)"
elif command -v snap >/dev/null 2>&1 && snap list discord >/dev/null 2>&1; then
    echo "Discord está instalado por Snap."
    snap list discord
elif command -v flatpak >/dev/null 2>&1 &&
    flatpak list | grep -qi "com.discordapp.Discord"; then
    echo "Discord está instalado por Flatpak."
    flatpak info com.discordapp.Discord | grep -E "Version|Versão"
else
    echo "Discord não está instalado."
fi

echo
echo "========================================"
echo " EXTENSÕES DO VS CODE"
echo "========================================"

verificar_extensao_vscode() {
    nome="$1"
    extensao="$2"

    if code --list-extensions 2>/dev/null |
        grep -Fxqi "$extensao"; then
        versao=$(
            code --list-extensions --show-versions 2>/dev/null |
                grep -Fi "$extensao@" |
                head -n 1
        )

        echo "✅ $nome"
        echo "   $versao"
    else
        echo "❌ $nome"
        echo "   Extensão não instalada: $extensao"
    fi
}

if command -v code >/dev/null 2>&1; then
    verificar_extensao_vscode \
        "GitLens" \
        "eamodio.gitlens"

    verificar_extensao_vscode \
        "Git Blame" \
        "waderyan.gitblame"

    verificar_extensao_vscode \
        "Gitmoji / Emoji Commits" \
        "seatonjiang.gitmoji-vscode"

    verificar_extensao_vscode \
        "Container Tools" \
        "ms-azuretools.vscode-containers"

    verificar_extensao_vscode \
        "Dev Containers" \
        "ms-vscode-remote.remote-containers"

    verificar_extensao_vscode \
        "Laravel Extension Pack" \
        "onecentlin.laravel-extension-pack"

    verificar_extensao_vscode \
        "PHP Debug" \
        "xdebug.php-debug"

    verificar_extensao_vscode \
        "PHP Intelephense" \
        "bmewburn.vscode-intelephense-client"

    verificar_extensao_vscode \
        "Prettier" \
        "esbenp.prettier-vscode"

    verificar_extensao_vscode \
        "ESLint" \
        "dbaeumer.vscode-eslint"

    verificar_extensao_vscode \
        "Vue - Official" \
        "vue.volar"
else
    echo "VS Code não está instalado."
fi

echo
echo "========================================"
echo " PACOTES INSTALADOS POR SNAP"
echo "========================================"

if command -v snap >/dev/null 2>&1; then
    snap list
else
    echo "Snap não está instalado."
fi

echo
echo "========================================"
echo " PACOTES INSTALADOS POR FLATPAK"
echo "========================================"

if command -v flatpak >/dev/null 2>&1; then
    flatpak list
else
    echo "Flatpak não está instalado."
fi

echo
echo "========================================"
echo " ATUALIZAÇÕES DISPONÍVEIS PELO APT"
echo "========================================"

echo "Para verificar corretamente, execute antes:"
echo
echo "sudo apt update"
echo

apt list --upgradable 2>/dev/null

echo
echo "========================================"
echo " VERIFICAÇÃO FINALIZADA"
echo "========================================"