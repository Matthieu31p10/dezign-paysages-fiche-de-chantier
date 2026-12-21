# Création complète dans Lovable Cloud

## Objectif
Repartir de zéro avec les fonctionnalités existantes du site, puis vérifier la compilation et les principaux parcours. Les anciennes données ne seront pas importées et l’ancienne source ne sera ni effacée ni modifiée. Aucune donnée métier fictive ne sera ajoutée.

## État vérifié
- Lovable Cloud ne contient actuellement aucune table applicative dans le schéma public.
- Le contrat conservé dans le code décrit 21 tables et les fonctions utilisées auparavant.
- Un adaptateur temporaire permet au code d’utiliser ce contrat ; il ne crée aucune table.
- Le site utilise des profils, des rôles et des paramètres d’entreprise.

## Étapes

### 1. Reconstituer la structure complète
Comparer le contrat conservé, le schéma Prisma, les migrations historiques et les requêtes réellement utilisées. Recréer les 21 tables nécessaires : profils, rôles, équipes, personnel, projets, affectations, documents, contraintes de planning, répartitions mensuelles, fiches de suivi, fiches vierges, consommables, consommables des fiches vierges, consommables enregistrés, tâches personnalisées, accès clients, paramètres, historique de connexion, sessions et journaux de sécurité et d’accès.

Préserver les noms attendus, les identifiants, les types, les valeurs par défaut, les relations et les calculs existants. Créer uniquement les paramètres techniques indispensables au démarrage ; laisser les informations d’entreprise et les listes métier vides.

### 2. Sécuriser les comptes et les accès
Configurer les comptes et les profils utilisés par le site. Conserver les quatre niveaux existants : lecture seule, utilisateur, responsable et administrateur. Stocker les rôles dans un espace protégé, sans attribution de privilèges depuis les champs modifiables par un utilisateur.

Prévoir une attribution contrôlée du premier administrateur, sans identifiants « admin/admin », sans promotion automatique du premier inscrit et sans demander de mot de passe dans le chat. Si l’identité du propriétaire n’est pas disponible, laisser uniquement cette attribution en attente.

Restaurer les fonctions nécessaires au site et protéger les données du personnel, les clients et les journaux. Ne pas reproduire de stockage de mots de passe clients en clair ni de vérification publique donnant accès à des données privées.

### 3. Rétablir les fichiers et les fonctionnalités
Créer les espaces de fichiers utilisés par les documents et images, avec accès privé ou public selon les besoins vérifiés et les permissions autorisées. Pour les documents privés, utiliser des liens temporaires.

Relier les écrans à la structure réelle et empêcher les chargements de données protégées avant la connexion. Vérifier notamment les paramètres, le personnel, les équipes, les projets, les fiches vierges et les consommables.

### 4. Supprimer la compatibilité temporaire
Après création réussie de la structure, utiliser les types générés par Lovable Cloud. Retirer l’adaptateur, son contrat historique et les alias temporaires, puis corriger les requêtes incompatibles sans changer les formules métier.

### 5. Vérifier et finaliser
- Vérifier les tables, relations, droits et fonctions réellement présents.
- Ajouter et exécuter des tests ciblés pour les règles d’accès et les choix de stockage modifiés.
- Vérifier dans le site la connexion et un parcours de création, lecture, modification et suppression avec des données temporaires, puis les supprimer.
- Contrôler les fiches, consommables, paramètres, fichiers et calculs représentatifs.
- Vérifier la compilation après la dernière modification et corriger toutes les erreurs signalées.
- Enregistrer les changements et préciser toute vérification qui dépend encore d’un compte propriétaire confirmé.

## Détails techniques
Utiliser les migrations Lovable Cloud pour le schéma et les outils de stockage pour les espaces de fichiers. Créer les fonctions avant les règles qui en dépendent. Ajouter les droits explicites, la sécurité au niveau des lignes et les index nécessaires, sans accès public aux données privées. Ne pas rejouer aveuglément les migrations historiques qui supposent une base déjà existante.

## Critères de réussite
La structure complète existe réellement dans Lovable Cloud, le site compile avec ses types réels, les parcours vérifiés utilisent Cloud et les calculs sont conservés. Les listes démarrent vides ; cela ne constitue pas un transfert des anciennes données.
