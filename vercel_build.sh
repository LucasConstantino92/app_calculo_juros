#!/usr/bin/env bash
set -euo pipefail

echo "==> Configurando acesso ao repositório privado lm_core..."

if [ -n "${SSH_PRIVATE_KEY:-}" ]; then
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"

  if [[ "$SSH_PRIVATE_KEY" == *"BEGIN"* ]]; then
    printf "%b\n" "$SSH_PRIVATE_KEY" > "$HOME/.ssh/id_vercel"
  else
    printf "%s" "$SSH_PRIVATE_KEY" | base64 -d > "$HOME/.ssh/id_vercel"
  fi
  chmod 600 "$HOME/.ssh/id_vercel"

  cat > "$HOME/.ssh/config" <<'EOF'
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_vercel
  IdentitiesOnly yes
  StrictHostKeyChecking accept-new
EOF
  chmod 600 "$HOME/.ssh/config"

  ssh-keyscan -t ed25519,rsa github.com >> "$HOME/.ssh/known_hosts" 2>/dev/null || true

  # Redireciona apenas o lm_core para SSH (compatível com Deploy Key específica do repo)
  git config --global url."git@github.com:LucasConstantino92/lm_core".insteadOf "https://github.com/LucasConstantino92/lm_core"
  echo "==> SSH configurado para lm_core."
elif [ -n "${GITHUB_TOKEN:-}" ]; then
  git config --global url."https://x-access-token:${GITHUB_TOKEN}@github.com/LucasConstantino92/lm_core".insteadOf "https://github.com/LucasConstantino92/lm_core"
  echo "==> Token HTTPS configurado para lm_core."
else
  echo "==> Aviso: nem SSH_PRIVATE_KEY nem GITHUB_TOKEN definidos. Prosseguindo com acesso público."
fi

echo "==> Instalando Flutter SDK (channel stable)..."
if [ ! -d "_flutter" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable _flutter
fi

export PATH="$PWD/_flutter/bin:$PATH"

flutter --version
flutter config --enable-web --no-analytics
flutter pub get

echo "==> Gerando build web..."
flutter build web --release

echo "==> Build concluído com sucesso em build/web!"
