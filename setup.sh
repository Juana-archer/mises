#!/bin/bash

# Couleurs pour l'affichage
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}🔧 MISE À JOUR DU BOT INSTAGRAM${NC}"
echo -e "${BLUE}========================================${NC}"

# 1. Cacher les fichiers (les renommer avec un point devant)
echo -e "${YELLOW}📦 Masquage des fichiers...${NC}"

for file in r.py task.py post.py check_installation.py; do
    if [ -f "$file" ]; then
        mv -f "$file" ".$file"
        echo -e "${GREEN}  ✅ $file → .$file${NC}"
    else
        echo -e "${RED}  ⚠️ $file introuvable, ignoré${NC}"
    fi
done

# 2. Supprimer les scripts d'installation et de lancement
echo -e "${YELLOW}🗑️ Suppression des anciens scripts...${NC}"
for script in install.sh launch.sh; do
    if [ -f "$script" ]; then
        rm -f "$script"
        echo -e "${GREEN}  ✅ $script supprimé${NC}"
    else
        echo -e "${RED}  ⚠️ $script introuvable${NC}"
    fi
done

# 3. Supprimer l'ancien fichier 'n'
echo -e "${YELLOW}🗑️ Suppression de l'ancien fichier 'n'...${NC}"
if [ -f "n" ]; then
    rm -f "n"
    echo -e "${GREEN}  ✅ ancien n supprimé${NC}"
else
    echo -e "${RED}  ⚠️ fichier 'n' non trouvé${NC}"
fi

# 4. Télécharger le nouveau fichier 'n' depuis le dépôt installation
echo -e "${YELLOW}📥 Téléchargement du nouveau fichier 'n' depuis GitHub...${NC}"
URL_N="https://raw.githubusercontent.com/Juana-archer/installation/main/n"

if command -v wget &> /dev/null; then
    wget -q --show-progress -O n "$URL_N"
elif command -v curl &> /dev/null; then
    curl -# -L -o n "$URL_N"
else
    echo -e "${RED}❌ Erreur : ni wget ni curl n'est installé${NC}"
    exit 1
fi

if [ $? -eq 0 ] && [ -f "n" ]; then
    echo -e "${GREEN}  ✅ Téléchargement de 'n' réussi${NC}"
    chmod +x n
    echo -e "${GREEN}  ✅ Fichier 'n' rendu exécutable${NC}"
else
    echo -e "${RED}❌ Échec du téléchargement de 'n'${NC}"
    exit 1
fi

# 5. Télécharger le fichier 'run' depuis le dépôt installation
echo -e "${YELLOW}📥 Téléchargement du fichier 'run' depuis GitHub...${NC}"
URL_RUN="https://raw.githubusercontent.com/Juana-archer/installation/main/run"

if command -v wget &> /dev/null; then
    wget -q --show-progress -O run "$URL_RUN"
elif command -v curl &> /dev/null; then
    curl -# -L -o run "$URL_RUN"
else
    echo -e "${RED}❌ Erreur : ni wget ni curl n'est installé${NC}"
    exit 1
fi

if [ $? -eq 0 ] && [ -f "run" ]; then
    echo -e "${GREEN}  ✅ Téléchargement de 'run' réussi${NC}"
    chmod +x run
    echo -e "${GREEN}  ✅ Fichier 'run' rendu exécutable${NC}"
else
    echo -e "${RED}❌ Échec du téléchargement de 'run'${NC}"
    exit 1
fi

# 6. Rendre ce script "setup.sh" caché après exécution
SCRIPT_NAME=$(basename "$0")
if [ -f "$SCRIPT_NAME" ]; then
    mv "$SCRIPT_NAME" ".$SCRIPT_NAME"
    echo -e "${GREEN}  ✅ $SCRIPT_NAME → .$SCRIPT_NAME (caché)${NC}"
fi

# 7. FIN - Ne lance rien automatiquement
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}✅ Configuration terminée !${NC}"
echo -e "${YELLOW}💡 Fichiers téléchargés : ./n et ./run${NC}"
echo -e "${YELLOW}💡 Pour lancer, exécutez : ./run ou ./n${NC}"
echo -e "${BLUE}========================================${NC}"
