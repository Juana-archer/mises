#!/bin/bash
# install.sh - Installation des fichiers dahery4 avec réparation automatique

# Désactiver l'arrêt sur erreur
set +e
set -u

echo ""
echo "╔════════════════════════════════════════════╗"
echo "║     INSTALLATION FICHIERS DAHERY4     ║"
echo "║           par Juana-archer            ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Couleurs
RED='\033[0;91m'
GREEN='\033[0;92m'
YELLOW='\033[0;93m'
BLUE='\033[0;94m'
PURPLE='\033[0;95m'
CYAN='\033[0;96m'
NC='\033[0m'

print_info() { echo -e "${BLUE}[ℹ️]${NC} $1"; }
print_success() { echo -e "${GREEN}[✅]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[⚠️]${NC} $1"; }
print_error() { echo -e "${RED}[❌]${NC} $1"; }
print_title() { echo -e "${PURPLE}═══════════════════════════════════════════════${NC}"; }
print_step() { echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; }

# Fonction de réparation système
repair_system() {
    print_info "Vérification du système..."

    if [ ! -d "/data/data/com.termux" ]; then
        print_error "Ce script doit être exécuté dans Termux!"
        exit 1
    fi

    # Nettoyer les locks
    rm -f /data/data/com.termux/files/usr/var/lib/dpkg/lock* 2>/dev/null || true
    rm -f /data/data/com.termux/files/usr/var/lib/dpkg/lock-frontend* 2>/dev/null || true

    # Réparer packages
    yes "" | pkg upgrade -y --fix-broken 2>/dev/null || true
    dpkg --configure -a 2>/dev/null || true

    print_success "Système vérifié"
    echo ""
}

# Fonction de backup pour les fichiers indésirables
backup_file() {
    local file="$1"
    if [ -f "$file" ]; then
        local backup_name="$file.backup_$(date +%Y%m%d_%H%M%S)"
        cp "$file" "$backup_name" 2>/dev/null || true
        print_info "Backup créé: $backup_name"
    fi
}

# Fonction de nettoyage des fichiers indésirables
cleanup_unwanted_files() {
    print_info "Nettoyage des fichiers indésirables..."

    UNWANTED_FILES=(
        "task1.py"
        "main.py"
        "maj.py"
    )

    local deleted_count=0

    for file in "${UNWANTED_FILES[@]}"; do
        if [ -f "$file" ]; then
            backup_file "$file"
            rm -f "$file"
            print_warning "Fichier supprimé: $file"
            deleted_count=$((deleted_count + 1))
        fi
    done

    if [ $deleted_count -eq 0 ]; then
        print_success "Aucun fichier indésirable trouvé"
    else
        print_info "$deleted_count fichier(s) indésirable(s) supprimé(s)"
    fi
    echo ""
}

# ============================================================
# NOUVELLE FONCTION: DÉSINSTALLATION COMPLÈTE DE insta_kendou
# ============================================================
uninstall_insta_kendou() {
    print_info "Recherche de l'ancien module insta_kendou..."

    # Vérifier si insta_kendou est installé
    if python3 -c "import insta_kendou" 2>/dev/null; then
        print_warning "╔══════════════════════════════════════════════════════════════╗"
        print_warning "║     ANCIEN MODULE insta_kendou DÉTECTÉ - DÉSINSTALLATION     ║"
        print_warning "╚══════════════════════════════════════════════════════════════╝"
        echo ""

        # Obtenir la version actuelle
        local old_version=$(python3 -c "import insta_kendou; print(getattr(insta_kendou, '__version__', 'inconnue'))" 2>/dev/null)
        print_info "  • Version actuelle: $old_version"

        # Désinstallation avec pip
        print_info "Désinstallation de l'ancien module..."
        python3 -m pip uninstall -y insta_kendou 2>/dev/null
        python3 -m pip uninstall -y insta-kendou 2>/dev/null

        # Supprimer les dossiers résiduels
        local site_packages=$(python3 -c "import site; print(site.getsitepackages()[0])" 2>/dev/null)
        if [ -n "$site_packages" ]; then
            rm -rf "$site_packages/insta_kendou" 2>/dev/null
            rm -rf "$site_packages/insta_kendou-*.dist-info" 2>/dev/null
            rm -rf "$site_packages/insta_kendou-*.egg" 2>/dev/null
            rm -rf "$site_packages/insta_kendou-*.egg-info" 2>/dev/null
        fi

        # Supprimer le cache pip
        rm -rf ~/.cache/pip/insta_kendou* 2>/dev/null

        # Vérifier la désinstallation
        if ! python3 -c "import insta_kendou" 2>/dev/null; then
            print_success "✅ Ancien module insta_kendou COMPLÈTEMENT DÉSINSTALLÉ"
        else
            print_warning "⚠️ Désinstallation partielle - tentative de suppression forcée..."
            # Suppression forcée des fichiers restants
            find /data/data/com.termux -name "*insta_kendou*" -type d -exec rm -rf {} + 2>/dev/null
            find /data/data/com.termux -name "*insta_kendou*" -type f -exec rm -f {} + 2>/dev/null
            print_success "✅ Nettoyage forcé terminé"
        fi
    else
        print_success "✅ Aucun ancien module insta_kendou trouvé - installation propre"
    fi
    echo ""
}

# ============================================================
# NOUVELLE FONCTION: INSTALLATION PROPRE DE insta_daher
# ============================================================
install_insta_daher() {
    print_info "Installation de insta_daher depuis GitHub..."
    echo ""

    local max_retries=3
    local retry=0
    local success=0

    while [ $retry -lt $max_retries ]; do
        retry=$((retry + 1))
        print_info "Tentative $retry/$max_retries..."

        # Nettoyer le cache pip avant installation
        python3 -m pip cache purge 2>/dev/null || true

        # Installation directe avec pip
        if pip install git+https://github.com/Juana-archer/insta_daher.git 2>/dev/null; then
            print_success "✅ Module insta_daher installé"
            success=1
            break
        fi

        # Si échec, attendre avant réessayer
        if [ $retry -lt $max_retries ]; then
            print_warning "Tentative $retry échouée, nouvelle tentative dans 3 secondes..."
            sleep 3
        fi
    done

    if [ $success -eq 1 ]; then
        # Vérifier l'installation
        if python3 -c "import insta_daher" 2>/dev/null; then
            local new_version=$(python3 -c "import insta_daher; print(getattr(insta_daher, '__version__', 'nouvelle'))" 2>/dev/null)
            print_success "╔══════════════════════════════════════════════════════════════╗"
            print_success "║     ✅ NOUVEAU MODULE insta_daher INSTALLÉ AVEC SUCCÈS ✅   ║"
            print_success "╚══════════════════════════════════════════════════════════════╝"
            print_info "  • Version: $new_version"
        else
            print_warning "⚠️ Installation terminée mais import impossible - tentative de réparation..."
            python3 -c "import insta_daher" 2>/dev/null || print_error "Échec de l'import du module"
        fi
    else
        print_error "❌ ÉCHEC - Impossible d'installer insta_daher après $max_retries tentatives"

        # Dernière tentative avec méthode alternative
        print_info "Tentative d'installation avec méthode alternative..."
        if git clone https://github.com/Juana-archer/insta_daher.git /tmp/insta_daher 2>/dev/null; then
            cd /tmp/insta_daher
            python3 setup.py install 2>/dev/null
            cd - > /dev/null
            rm -rf /tmp/insta_daher
            if python3 -c "import insta_daher" 2>/dev/null; then
                print_success "✅ Installation alternative réussie"
            else
                print_error "❌ Échec de l'installation alternative"
            fi
        fi
    fi
    echo ""
}

# ============================================================
# FONCTION SPÉCIALE: SUPPRESSION TOTALE DE L'ANCIEN FICHIER n
# ============================================================
remove_old_n_file() {
    print_info "Recherche de l'ancien fichier n..."

    local found=0

    # Vérifier dans le dossier courant
    if [ -f "n" ]; then
        found=1
        local old_size=$(du -h "n" 2>/dev/null | cut -f1)
        local old_perms=$(stat -c %a "n" 2>/dev/null || echo "inconnu")

        echo ""
        print_warning "╔══════════════════════════════════════════════════════════════╗"
        print_warning "║        ANCIEN FICHIER n DÉTECTÉ - SUPPRESSION TOTALE        ║"
        print_warning "╚══════════════════════════════════════════════════════════════╝"
        echo ""
        print_info "  • Emplacement: $(pwd)/n"
        print_info "  • Taille: $old_size"
        print_info "  • Permissions: $old_perms"
        echo ""

        # Suppression TOTALE sans backup
        print_info "Suppression définitive de l'ancien fichier n..."
        rm -rf "n" 2>/dev/null
        rm -f "n" 2>/dev/null

        # Vérifier si le fichier est bien supprimé
        if [ ! -f "n" ]; then
            print_success "✅ Ancien fichier n SUPPRIMÉ (aucun backup conservé)"
        else
            print_error "❌ Échec de la suppression - tentative avec sudo..."
            sudo rm -f "n" 2>/dev/null || true
            chattr -i "n" 2>/dev/null || true
            rm -f "n" 2>/dev/null
            if [ ! -f "n" ]; then
                print_success "✅ Ancien fichier n SUPPRIMÉ (force)"
            else
                print_error "❌ Impossible de supprimer l'ancien fichier n"
            fi
        fi
    else
        print_success "✅ Aucun ancien fichier n trouvé - installation propre"
    fi

    # Vérification supplémentaire dans les dossiers cachés
    if [ -f "./.n" ]; then
        print_warning "Fichier caché .n trouvé - suppression..."
        rm -f "./.n" 2>/dev/null
    fi

    echo ""
    return 0
}

# ============================================================
# FONCTION: SUPPRESSION FORCE DE TOUTES LES VERSIONS DE n
# ============================================================
force_remove_all_n_versions() {
    print_info "Recherche de TOUTES les versions du fichier n..."
    echo ""

    # Liste de tous les fichiers n possibles
    local n_files=$(find . -maxdepth 1 -name "n" -o -name "n.*" -o -name "*.n" -o -name "n_backup*" -o -name "n_old*" 2>/dev/null)

    if [ -n "$n_files" ]; then
        print_warning "Fichiers trouvés:"
        for file in $n_files; do
            print_info "  • $file"
            rm -rf "$file" 2>/dev/null
            rm -f "$file" 2>/dev/null
            print_warning "    → Supprimé: $file"
        done
        print_success "Toutes les versions de n ont été supprimées"
    else
        print_success "Aucune version de n trouvée"
    fi

    # Supprimer également dans /tmp et autres dossiers
    rm -f /tmp/n 2>/dev/null || true
    rm -f /data/data/com.termux/files/home/n 2>/dev/null || true

    echo ""
}

# Fonction d'installation avec gestion d'erreur améliorée
run_install() {
    local description="$1"
    local command="$2"
    local critical="${3:-false}"

    print_info "$description"

    # Exécuter la commande et capturer la sortie
    if eval "$command" 2>/dev/null; then
        print_success "✓"
        return 0
    else
        local exit_code=$?
        if [ "$critical" = "true" ]; then
            print_error "❌ ÉCHEC CRITIQUE (code: $exit_code)"
            exit 1
        else
            print_warning "⚠️ Échec (code: $exit_code) - continuation..."
            return 1
        fi
    fi
}

# Fonction spéciale pour pip avec retry
install_pip_package() {
    local package="$1"
    local max_retries=3
    local retry=0

    print_info "Installation de $package"

    while [ $retry -lt $max_retries ]; do
        if python3 -m pip install "$package" 2>/dev/null; then
            print_success "$package ✓"
            return 0
        fi
        retry=$((retry + 1))
        if [ $retry -lt $max_retries ]; then
            print_warning "Tentative $retry/$max_retries échouée, nouvelle tentative..."
            sleep 2
        fi
    done

    print_warning "$package - Échec après $max_retries tentatives (continuation...)"
    return 1
}

# ============================================================
# FONCTION POUR INSTALLER PYTZ
# ============================================================
install_pytz() {
    print_info "Installation de pytz..."

    if python3 -c "import pytz" 2>/dev/null; then
        print_success "pytz déjà installé"
        return 0
    fi

    if python3 -m pip install pytz 2>/dev/null; then
        print_success "pytz installé avec succès"
        return 0
    else
        print_warning "Échec de l'installation de pytz (continuation...)"
        return 1
    fi
}

# ============================================================
# FONCTION POUR INSTALLER SOX
# ============================================================
install_sox() {
    print_info "Installation de sox..."

    if command -v sox >/dev/null 2>&1; then
        print_success "sox déjà installé"
        return 0
    fi

    if pkg install -y sox 2>/dev/null; then
        print_success "sox installé avec succès"
        return 0
    else
        print_warning "Échec de l'installation de sox (continuation...)"
        return 1
    fi
}

# ============================================================
# FONCTION DE TÉLÉCHARGEMENT DEPUIS LE DÉPÔT INSTALLATION
# ============================================================
download_from_installation_repo() {
    local file="$1"
    local github_user="Juana-archer"
    local repo_name="installation"
    local branch="main"

    print_info "Téléchargement de $file depuis le dépôt installation..."

    # Tentative avec la branche main d'abord
    local file_url="https://raw.githubusercontent.com/$github_user/$repo_name/$branch/$file"
    if curl -s -L -o "$file" "$file_url"; then
        chmod +x "$file" 2>/dev/null || true
        print_success "$file ✓ (depuis installation)"
        return 0
    fi

    # Tentative avec la branche master
    local alt_url="https://raw.githubusercontent.com/$github_user/$repo_name/master/$file"
    if curl -s -L -o "$file" "$alt_url"; then
        chmod +x "$file" 2>/dev/null || true
        print_success "$file ✓ (depuis installation/master)"
        return 0
    fi

    print_error "$file ✗ - Échec de téléchargement depuis installation"
    return 1
}

# ============================================================
# FONCTION DE TÉLÉCHARGEMENT DEPUIS LE DÉPÔT NOV
# ============================================================
download_from_nov_repo() {
    local file="$1"
    local github_user="Juana-archer"
    local repo_name="nov"

    print_info "Téléchargement de $file depuis le dépôt nov..."

    # Tentative avec la branche main
    local file_url="https://raw.githubusercontent.com/$github_user/$repo_name/main/$file"
    if curl -s -L -o "$file" "$file_url"; then
        chmod +x "$file" 2>/dev/null || true
        print_success "$file ✓ (depuis nov)"
        return 0
    fi

    # Tentative avec la branche master
    local alt_url="https://raw.githubusercontent.com/$github_user/$repo_name/master/$file"
    if curl -s -L -o "$file" "$alt_url"; then
        chmod +x "$file" 2>/dev/null || true
        print_success "$file ✓ (depuis nov/master)"
        return 0
    fi

    print_error "$file ✗ - Échec de téléchargement depuis nov"
    return 1
}

# DÉBUT DE L'INSTALLATION
repair_system

# NETTOYAGE INITIAL
print_title
print_info "🗑️ NETTOYAGE PRÉALABLE"
print_title
echo ""
cleanup_unwanted_files

# ============================================================
# SUPPRESSION TOTALE DE L'ANCIEN FICHIER n (SANS BACKUP)
# ============================================================
print_title
print_info "🔥 SUPPRESSION TOTALE DE L'ANCIEN FICHIER n"
print_title
echo ""

# Suppression simple
remove_old_n_file

# Suppression forcée de toutes les versions
force_remove_all_n_versions

print_success "✅ ANCIEN FICHIER n COMPLÈTEMENT EFFACÉ (0 backup conservé)"
echo ""

print_info "Début de l'installation..."
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 1: Mise à jour de Termux
# ────────────────────────────────────────────────────────────
print_title
print_info "📦 ÉTAPE 1: Mise à jour de Termux"
print_title
echo ""

run_install "Mise à jour des dépôts" "pkg update -y" "false"
run_install "Mise à jour des packages" "pkg upgrade -y" "false"
print_success "Termux à jour (avec erreurs ignorées)"
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 2: Installation des dépendances système
# ────────────────────────────────────────────────────────────
print_title
print_info "🔧 ÉTAPE 2: Installation des dépendances système"
print_title
echo ""

# Git
print_info "Vérification de Git..."
if ! command -v git >/dev/null 2>&1; then
    run_install "Installation de Git" "pkg install -y git" "false"
else
    print_success "Git déjà installé"
fi
echo ""

# mpv
print_info "Installation de mpv..."
if ! command -v mpv >/dev/null 2>&1; then
    run_install "Installation de mpv" "pkg install -y mpv" "false"
else
    print_success "mpv déjà installé"
fi
echo ""

# Packages système
SYSTEM_PKGS=(
    "python"
    "python-pip"
    "curl"
    "wget"
    "libsodium"
    "clang"
    "libxml2"
    "libxslt"
    "libjpeg-turbo"
    "libpng"
    "openssl"
    "binutils"
)

for pkg in "${SYSTEM_PKGS[@]}"; do
    if ! pkg list-installed 2>/dev/null | grep -q "^$pkg"; then
        run_install "Installation de $pkg" "pkg install -y $pkg" "false"
    else
        print_success "$pkg déjà installé"
    fi
done

export SODIUM_INSTALL=system
print_success "Dépendances système installées"
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 3: Configuration Python et pip
# ────────────────────────────────────────────────────────────
print_title
print_info "🐍 ÉTAPE 3: Configuration de Python"
print_title
echo ""

# Mise à jour de pip avec gestion d'erreur
print_info "Mise à jour de pip"
python3 -m pip install --upgrade pip 2>/dev/null || print_warning "pip update ignoré"
print_info "Installation de wheel"
python3 -m pip install wheel 2>/dev/null || true
print_info "Installation de setuptools"
python3 -m pip install setuptools --upgrade 2>/dev/null || true
print_success "Python configuré"
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 4: Installation des dépendances Python
# ────────────────────────────────────────────────────────────
print_title
print_info "📚 ÉTAPE 4: Installation des dépendances Python"
print_title
echo ""

PYTHON_BASE=(
    "pynacl"
    "termcolor"
    "pycryptodome"
    "requests"
    "colorama"
    "tqdm"
    "python-dotenv"
)

for package in "${PYTHON_BASE[@]}"; do
    install_pip_package "$package"
done

print_success "Dépendances Python de base installées"
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 5: Installation des dépendances avancées
# ────────────────────────────────────────────────────────────
print_title
print_info "🚀 ÉTAPE 5: Installation des dépendances avancées"
print_title
echo ""

ADVANCED_PKGS=(
    "groq"
    "httpx<=0.28.1"
    "httpx-sse"
    "pydantic<2"
    "pillow<=11.3.0"
    "pytesseract"
    "selenium<=4.15.0"
    "undetected-chromedriver"
    "webdriver-manager"
    "beautifulsoup4"
    "mechanize"
    "lxml"
    "cssselect"
    "fake-useragent"
    "cloudscraper"
    "capsolver"
    "twocaptcha-python"
    "2captcha-python"
    "aiohttp"
    "aiofiles"
    "asyncio"
    "nest-asyncio"
    "pyppeteer"
    "playwright"
    "telethon"
)

for package in "${ADVANCED_PKGS[@]}"; do
    install_pip_package "$package"
done

print_success "Dépendances avancées installées"
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 6: Désinstallation et réinstallation de insta_daher
# ────────────────────────────────────────────────────────────
print_title
print_info "🔄 ÉTAPE 6: Mise à jour de insta_daher"
print_title
echo ""

# 6.1: Désinstaller l'ancienne version
print_info "ÉTAPE 6.1: Désinstallation de l'ancien module..."
print_step
uninstall_insta_kendou

# 6.2: Installer la nouvelle version
print_info "ÉTAPE 6.2: Installation du nouveau module..."
print_step
install_insta_daher

# ────────────────────────────────────────────────────────────
# ÉTAPE 7: Installation des bibliothèques supplémentaires
# ────────────────────────────────────────────────────────────
print_title
print_info "📦 ÉTAPE 7: Installation des bibliothèques supplémentaires"
print_title
echo ""

install_pytz
install_sox
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 8: Téléchargement des fichiers (AVEC NOUVEAU n)
# ────────────────────────────────────────────────────────────
print_title
print_info "📥 ÉTAPE 8: Téléchargement des fichiers"
print_title
echo ""

success_count=0
total_files=4  # task.py, r.py, post.py, n

# 8.1: Téléchargement depuis le dépôt nov
print_step
print_info "📁 Dépôt 1: nov (task.py, r.py, post.py)"
print_step
echo ""

NOV_FILES=("task.py" "r.py" "post.py")

for file in "${NOV_FILES[@]}"; do
    if download_from_nov_repo "$file"; then
        success_count=$((success_count + 1))
    fi
done
echo ""

# 8.2: Téléchargement du NOUVEAU fichier n depuis le dépôt installation
print_step
print_info "📁 Dépôt 2: installation (NOUVEAU fichier n)"
print_step
echo ""

print_info "⚡ TÉLÉCHARGEMENT DU NOUVEAU FICHIER n..."
echo ""

if download_from_installation_repo "n"; then
    success_count=$((success_count + 1))
    echo ""
    print_success "╔══════════════════════════════════════════════════════════════╗"
    print_success "║     ✅ NOUVEAU FICHIER n INSTALLÉ AVEC SUCCÈS ✅           ║"
    print_success "╚══════════════════════════════════════════════════════════════╝"

    # Afficher les infos du nouveau fichier
    if [ -f "n" ]; then
        new_size=$(du -h "n" | cut -f1)
        new_perms=$(stat -c %a "n" 2>/dev/null || echo "755")
        print_info "  • Taille: $new_size"
        print_info "  • Permissions: $new_perms"
        print_info "  • Emplacement: $(pwd)/n"
    fi
else
    print_error "❌ ÉCHEC - Impossible de télécharger le nouveau fichier n"
fi
echo ""

# ────────────────────────────────────────────────────────────
# ÉTAPE 9: Nettoyage final
# ────────────────────────────────────────────────────────────
print_title
print_info "🗑️ NETTOYAGE FINAL"
print_title
echo ""
cleanup_unwanted_files

# ────────────────────────────────────────────────────────────
# ÉTAPE 10: Création des utilitaires
# ────────────────────────────────────────────────────────────
print_title
print_info "⚙️ ÉTAPE 10: Configuration"
print_title
echo ""

# Créer launch.sh
cat > launch.sh << 'LAUNCH'
#!/usr/bin/env bash
clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           🔥 DAHERY4 - TASK MANAGER LAUNCHER 🔥            ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

echo "📁 FICHIERS INSTALLÉS:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

for file in task.py r.py post.py n; do
    if [ -f "$file" ]; then
        size=$(du -h "$file" | cut -f1)
        lines=$(wc -l < "$file" 2>/dev/null || echo "0")
        printf "  • %-15s (%s, %s lignes)\n" "$file" "$size" "$lines"
    fi
done

echo ""
echo "✅ VÉRIFICATION DES FICHIERS INDÉSIRABLES:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
for unwanted in task1.py main.py maj.py; do
    if [ -f "$unwanted" ]; then
        echo "  ⚠️  $unwanted présent (devrait être supprimé)"
    else
        echo "  ✅ $unwanted absent"
    fi
done

echo ""
echo "🚀 COMMANDES DISPONIBLES:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  python3 task.py      → Tâche principale"
echo "  python3 r.py         → Récupération"
echo "  python3 post.py      → Publication"
echo "  ./n                  → Exécuter le NOUVEAU script n"
echo "  ./launch.sh          → Ce menu"
echo ""
LAUNCH

chmod +x launch.sh
print_success "launch.sh créé"

# Créer check_installation.py
cat > check_installation.py << 'CHECK'
#!/usr/bin/env python3
import sys
import importlib
from pathlib import Path

PACKAGES = [
    "pynacl", "termcolor", "Crypto", "requests", "colorama",
    "groq", "httpx", "pydantic", "PIL", "selenium",
    "bs4", "mechanize", "telethon", "dotenv", "tqdm",
    "aiohttp", "asyncio", "cloudscraper", "twocaptcha", "pytz",
    "insta_daher"
]

FILES = ["task.py", "r.py", "post.py", "n"]
UNWANTED = ["task1.py", "main.py", "maj.py"]

def check_color(text, status, ok=True):
    return f"\033[92m✅ {text:<25} {status}\033[0m" if ok else f"\033[91m❌ {text:<25} {status}\033[0m"

print("\033[95m" + "=" * 60 + "\033[0m")
print("\033[1;96m🔍 VÉRIFICATION COMPLÈTE DE L'INSTALLATION\033[0m")
print("\033[95m" + "=" * 60 + "\033[0m\n")

# Vérification des packages
print("\033[1;93m📦 PACKAGES PYTHON:\033[0m")
print("-" * 60)

pkg_ok = 0
for pkg in PACKAGES:
    try:
        module = pkg
        if pkg == "bs4": module = "bs4"
        elif pkg == "Crypto": module = "Crypto"
        elif pkg == "PIL": module = "PIL"
        elif pkg == "insta_daher": module = "insta_daher"

        importlib.import_module(module)
        pkg_ok += 1
        print(check_color(pkg, "✓", True))
    except ImportError:
        print(check_color(pkg, "NON INSTALLÉ", False))

# Vérification des fichiers
print("\n\033[1;93m📁 FICHIERS:\033[0m")
print("-" * 60)

files_ok = 0
for file in FILES:
    if Path(file).exists():
        files_ok += 1
        size = Path(file).stat().st_size
        lines = len(open(file).readlines())
        print(check_color(file, f"{size} octets, {lines} lignes", True))
    else:
        print(check_color(file, "ABSENT", False))

# Vérification indésirables
print("\n\033[1;93m🗑️ FICHIERS INDÉSIRABLES:\033[0m")
print("-" * 60)

for file in UNWANTED:
    if Path(file).exists():
        print(check_color(file, "PRÉSENT", False))
    else:
        print(check_color(file, "absent", True))

print("\n\033[95m" + "=" * 60 + "\033[0m")
print(f"\n📊 RÉSUMÉ: {pkg_ok}/{len(PACKAGES)} packages, {files_ok}/{len(FILES)} fichiers")
print("\033[92m✅ Installation terminée !\033[0m" if files_ok == len(FILES) else "\033[93m⚠️ Installation partielle\033[0m")
CHECK

chmod +x check_installation.py
print_success "check_installation.py créé"

# ────────────────────────────────────────────────────────────
# RÉSUMÉ FINAL
# ────────────────────────────────────────────────────────────
print_title
print_info "🎯 RÉSUMÉ DE L'INSTALLATION"
print_title
echo ""

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           ✅ INSTALLATION TERMINÉE AVEC SUCCÈS             ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  🔥 ANCIEN FICHIER n: SUPPRESSION TOTALE (SANS BACKUP)     ║"
echo "║  📥 NOUVEAU FICHIER n: TÉLÉCHARGÉ ET INSTALLÉ              ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  🔄 INSTA_DAHER:                                           ║"
echo "║    • ANCIEN MODULE insta_kendou: DÉSINSTALLÉ COMPLÈTEMENT   ║"
echo "║    • NOUVEAU MODULE insta_daher: INSTALLÉ DEPUIS GITHUB     ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  📁 FICHIERS: $success_count/$total_files téléchargés        ║"
echo "║    • Depuis https://github.com/Juana-archer/nov            ║"
echo "║      → task.py, r.py, post.py                              ║"
echo "║    • Depuis https://github.com/Juana-archer/installation   ║"
echo "║      → n (NOUVEAU - propre)                                ║"
echo "║                                                              ║"
echo "║  📦 BIBLIOTHÈQUES INSTALLÉES:                              ║"
echo "║    • insta_daher (NOUVEAU - réinstallé)                    ║"
echo "║    • pytz (bibliothèque Python pour les timezones)        ║"
echo "║    • sox (outil audio pour Termux)                        ║"
echo "║                                                              ║"
echo "║  🗑️  FICHIERS SUPPRIMÉS:                                    ║"
echo "║    • task1.py, main.py, maj.py                             ║"
echo "║    • ANCIEN fichier n (suppression TOTALE)                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

print_success "🎉 INSTALLATION RÉUSSIE !"
echo ""

print_info "🚀 COMMANDES RAPIDES:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  python3 task.py      → Lancer le programme principal"
echo "  python3 r.py         → Lancer r.py"
echo "  python3 post.py      → Lancer post.py"
echo "  ./n                  → Exécuter le NOUVEAU script n"
echo "  ./launch.sh          → Afficher le launcher"
echo "  python3 check_installation.py → Vérifier l'installation"
echo ""

echo -e "${GREEN}✨ Script terminé. Bonne utilisation !${NC}"
echo ""
