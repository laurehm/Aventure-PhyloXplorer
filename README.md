

# Projet Long M1 Informatique Batantou-Hamme

**Projet** : Construction d'un Arbre Phylogénétique en OCaml

# Prérequis
Avant de lancer le projet, assurez-vous d’avoir installé les éléments suivants sur votre machine :

- OCaml (version 4.14 ou supérieure recommandée)

- Dune (outil de construction OCaml)

- Raylib

- Raygui

- Yojson

# Lancement du jeu
Depuis la racine du projet, lancez : `dune exec -- src/main.exe`
## À quel problème répond-il ? Quels sont les objectifs ?

Notre projet est un jeu vidéo ayant pour objectif l’apprentissage de la classi-
fication phylogénétique. Le projet consiste en la création d’un jeu interactif
développé en OCaml, structuré en deux parties distinctes : le mode explo-
ration et le mode laboratoire.

**Mode exploration**
Dans le ce mode, le joueur évolue sur une carte 2D com-
posée de divers environnements tels que des forêts, des déserts et d’autres
paysages variés. Durant ses déplacements, le joueur peut trouver différents
outils pour examiner les objets présents dans ces zones et découvrir ainsi de
nouvelles espèces. Au fur et à mesure que le joueur identifie ces espèces, des
zones supplémentaires de la carte deviennent accessibles, élargissant les possi-
bilités d’exploration et de découvertes.

**Mode Laboratoire**
Le laboratoire permet une étude approfondie des espèces
découvertes. Le joueur peut placer chaque espèce en observation afin d’en
découvrir progressivement les caractéristiques détaillées. Il doit également at-
tribuer un nom à chaque espèce. L’ADN, constituant l’identité unique de
l’espèce, reste toutefois fixe et immuable. Une fois ces informations complétées,
l’espèce est officiellement enregistrée dans le jeu.
   Après enregistrement, l’espèce peut être intégrée à un arbre phylogénétique
interactif. Initialement, seule une insertion manuelle est proposée : le joueur
visualise l’arbre et choisit précisément l’endroit d’insertion. Des algorithmes
d’intégration automatique sont progressivement débloqués.
   Le laboratoire offre aussi une interface de visualisation interactive des découvertes
du joueur. Il est possible de choisir une espèce comme racine de l’arbre à af-
ficher, avec une coloration dynamique des branches et des nœuds selon des
critères tels que le groupe taxonomique ou le degré d’évolution. Enfin, le joueur
peut sélectionner plusieurs espèces afin de visualiser clairement leurs ancêtres
communs grâce à un algorithme de parcours d’arbre, mettant en évidence les
relations évolutives.

Ce projet sera considéré comme réussi s’il offre une expérience fluide, immer-
sive et éducative, alliant exploration captivante, gestion intuitive des découvertes
biologiques et visualisation claire des arbres phylogénétiques.
      
## Testabilité

## Originalité du projet (sujet, méthode, etc.)

**Langage :** OCaml

Le projet est entièrement développé en OCaml, un langage adapté aux manipulations de structures de données complexes.
Structure de données : Arbre binaire

- Chaque espèce est représentée comme un nœud dans un arbre binaire.
- Chaque nœud contient :
    Le nom de l’espèce.
    Ses caractéristiques.
    Un identifiant ADN unique.
    Ses deux sous-branches (descendants).

**Interface graphique :**

- `Graphics` :
        Utilisé pour représenter graphiquement l’arbre phylogénétique.
        Fonctionnalités :
            Affichage interactif des branches et des nœuds.
            Coloration des branches selon des critères évolutifs.
            Interaction via clics pour ajouter ou manipuler les espèces dans l’arbre.

- `Zenity` :
        Utilisé pour des interactions utilisateur simples (entrées, choix, messages).
        Fonctionnalités :
            Collecte de données sur les espèces découvertes (nom, caractéristiques).
            Choix des algorithmes à utiliser pour construire ou modifier l’arbre.

- `SFML` :
        Utilisé pour construire la map où ce déplace le personnage en 2D.

**Description des algorithmes:**

- `Algorithme UPGMA` (Unweighted Pair Group Method with Arithmetic Mean)

    Rôle : Permet de construire un arbre phylogénétique basé sur une matrice de distances entre espèces. Il regroupe les espèces en fonction de leurs similarités génétiques (analyse de l’ADN).

    Principe :
        Initialement, chaque espèce est considérée comme un nœud indépendant.
        Regrouper les deux espèces les plus proches (ayant la plus petite distance dans la matrice).
        Former un nouveau nœud qui devient l’ancêtre commun des deux espèces.
        Répéter jusqu’à ce qu’il ne reste qu’un seul nœud (la racine de l’arbre).

- `Algorithme Neighbor-Joining` (NJ)

    Rôle : Une méthode plus rapide et plus précise pour construire un arbre phylogénétique à partir d'une matrice de distances.

    Principe :
        Calculer une matrice Q basée sur les distances entre espèces (qui tient compte de l’arbre entier pour minimiser les erreurs).
        Identifier les deux espèces ou groupes à fusionner.
        Ajouter un nœud représentant leur ancêtre commun.
        Répéter jusqu’à ce qu’il ne reste qu’un seul nœud.

    NJ regroupe les espèces en fonction de leur distance avec l'ensemble des autres espèces, et non pas de leur distance entre elles. Ce faisant, NJ minimise aussi la longueur totale des branches. Dans l'arbre UPGMA, les distances ne sont pas additives.

## Pourquoi ce n’est pas qu’un collage d’API ?

## Calendrier/Jalons
**Mode exploration**
- Mise en place initiale du projet (environnement OCaml, Raylib).
- Carte interactive, déplacements fonctionnels.
- Gestion des obstacles, inventaire fonctionnel avec sauvegarde et charge-
ment JSON.
- Génération des environnements aléatoires et outils à trouver.
- Implémentation complète des mécanismes d’exploration (découverte des
espèces avec outils).
- Déblocage progressif des zones selon les espèces trouvées.

**Mode laboratoire**
- Interface du mode laboratoire.
- Observation et enregistrement des espèces découvertes.
- Implémentation de la structure de l’arbre phylogénétique (types et af-
fichage graphique clair).
- Implémentation de l’ajout manuel puis automatique(algorithme) à l’arbre
phylogénétique.
- Visualisation interactive de l’arbre, avec coloration selon des critères.
- Fonctionnalité d’affichage des ancêtres communs :
- Sélection multiple d’espèces par l’utilisateur.
- Algorithme de parcours (en profondeur ou autre) pour déterminer l’arbre
minimal reliant ces espèces.
- Affichage clair de l’ancêtre commun.

**Tâches transverses**
- Structure du projet en modules clairs : Types, JSON, Jeu, Graphic, Main,
Phylo.
- Sauvegarde et chargement robuste (JSON).
- Optimisations finales, tests approfondis.
