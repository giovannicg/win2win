#!/bin/bash

# Script de deployment para Win2Win Ecuador
# Uso: ./deploy.sh [all|functions|hosting|rules]

set -e

echo "🚀 Win2Win Ecuador - Deployment Script"
echo "========================================"

DEPLOY_TYPE=${1:-all}

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

deploy_functions() {
    echo -e "${YELLOW}📦 Building Cloud Functions...${NC}"
    cd functions
    npm install
    npm run build
    cd ..
    
    echo -e "${YELLOW}☁️  Deploying Cloud Functions...${NC}"
    firebase deploy --only functions
    echo -e "${GREEN}✅ Cloud Functions deployed!${NC}"
}

deploy_hosting() {
    echo -e "${YELLOW}📦 Building Admin Panel...${NC}"
    cd admin_panel
    npm install
    npm run build
    cd ..
    
    echo -e "${YELLOW}🌐 Deploying Hosting...${NC}"
    firebase deploy --only hosting
    echo -e "${GREEN}✅ Admin Panel deployed!${NC}"
}

deploy_rules() {
    echo -e "${YELLOW}🔒 Deploying Security Rules...${NC}"
    firebase deploy --only firestore:rules,storage:rules
    echo -e "${GREEN}✅ Security Rules deployed!${NC}"
}

deploy_indexes() {
    echo -e "${YELLOW}📊 Deploying Firestore Indexes...${NC}"
    firebase deploy --only firestore:indexes
    echo -e "${GREEN}✅ Indexes deployed!${NC}"
}

case $DEPLOY_TYPE in
    functions)
        deploy_functions
        ;;
    hosting)
        deploy_hosting
        ;;
    rules)
        deploy_rules
        deploy_indexes
        ;;
    all)
        echo -e "${YELLOW}Deploying everything...${NC}"
        deploy_rules
        deploy_indexes
        deploy_functions
        deploy_hosting
        echo -e "${GREEN}🎉 All components deployed successfully!${NC}"
        ;;
    *)
        echo "Usage: $0 [all|functions|hosting|rules]"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo -e "${GREEN}Deployment completed!${NC}"
echo "Admin Panel: https://win2win-ecuador-9a148.web.app"
echo "========================================"

