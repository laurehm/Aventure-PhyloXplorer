# 15/10/2024 Aubian

Revenez la semaine prochaine.

Idée 1 : 
rajouter une notion de géolocalisation sur la carte :
trivial et inutile si c'est fait avec juste des coordonnées GPS,
beaucoup plus pertinent si vous faites ça avec de la triangulisation avec des bornes dans les batiments.
Si vous faites ça :
[ ] S'intéresser aux problèmes techniques qui vont se poser à vous, et expliciter ceux-ci dans le README


Idée 2 (préférée) :
faire un jeu-vidéo en OCaml où vous manipuleriez des espèces d'arbres/animaux/autres,
et il y aurait des manipulations de l'arbre philogénétique.
[ ] chercher les détails techniques sur comment faire votre jeu-vidéo
	(quelle librairie graphique etc.) et les décrire précisément dans le README
[ ] décrire dans le README le projet de manière détaillé avec des types à la OCaml
[ ] trouver des réelles utilités et des trucs intéressants à faire
	avec l'arbre philogénétique (idée simple : trouver le plus proche
	ancètre commun, mais c'est pas suffisant il faut d'autres idées). On
	veut des idées détaillées, avec des noms d'algorithmes etc.

# 22/11/2024 Bernardi

[ ] Implementer un prototype de UI en utilisant
https://github.com/tjammer/raylib-ocaml
[ ] Ecrire les types et les interfaces des fonctions
[ ] Trouver des papiers / livres qui detaillent des algorithmes
	d'affichage pour arbres phylogénétique
[ ] Est'ce que il y a déjà des APIs en ocaml pour affichier les arbres
phylogénétique ?

# 19/03/2025 Aubian

Ça fait très longtemps qu'elles ne sont pas venues… Le jeu est une sorte de Minecraft vu du dessus, où on récupère des espèces qu'on peut ensuite analyser. Le joueur construit au fur et à mesure un arbre phylogénétique des espèces recontrées.
La contribution algo devrait être :
  - manipuler cet arbre pour faire des algos classiques dessus (LCA, sous-arbre des nœuds ayant une certaine propriétés)
  - trouver quelle est la façon naturelle de rajouter un nœud dans l'arbre (algo UPGMA, neigbour joining)

Tous les commits ont été faits le 12 et le 13 mars, c'est **vraiment pas régulier** (clairement, vu le travail accompli, tout n'a pas été fait en 2 jours, mais il faut vraiment penser à commit)

TODO
[X] venir nous voir beaucoup plus souvent
[X] commit plus souvent
[ ] coder les algos intéressants = coder la partie laboratoire
[X] moins important : rajouter des sprites
[X] les jalons sont dans le rapport : les mettre dans le README
[X] rajouter dans le README comment lancer le projet

# 02/04/2025 Aubian


Les sprites/l'interface sont bien, il faut se concentrer sur la partie "algorithmique" : c'est surtout ça qu'on veut juger !
Je pense que vous devriez faire UPGMA/NJ puis LCA, mais c'est évidemment votre choix.

[ ] coder la récupération des ressources
[ ] coder les algos intéressants = coder la partie laboratoire

# 09/04/2025 Aubian

DONE
[~] coder les algos intéressants = coder la partie laboratoire
[~] coder la récupération des ressources

UPGMA est raccordé au labo, c'est bien

TODO
[ ] upgma (et distance-hamming) n'est pas écrit de façon fonctionnelle, vous devriez modifier ça
[ ] de manière générale, le code dans phylo.ml est pas très fonctionnel
[ ] implémenter le fait de récupérer des espèces
[ ] implémenter LCA
[ ] Rajout affichage arbre phylo

# 07/05/2025 Degorre

DONE

[X] Rajout affichage arbre phylo
[X] upgma (et distance-hamming) n'est pas écrit de façon fonctionnelle, vous devriez modifier ça
[/] de manière générale, le code dans phylo.ml est pas très fonctionnel
[/] implémenter le fait de récupérer des espèces
[/] implémenter LCA

TODO

[ ] finir récupération espèces
[ ] LCA : modélisation des ancêtres par un type différent d'une espèce concrètement observée (dont le génome ne serait que partiellement connu). Intégration dans les arbres et dans UPGMA.
[ ] variété dans les cartes (plus de terrains différents, plus d'espèces)
[ ] préparer la soutenance
