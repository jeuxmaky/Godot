# Battle Royale Haïti — mode Exploration libre v0.9.1

## Changements demandés
- Le mode par défaut est l'exploration libre.
- Le code de zone sûre, de réduction et de dégâts de zone n'est pas exécuté dans ce mode.
- Aucun bot n'est généré dans ce mode.
- Les dégâts du joueur sont neutralisés et le joueur commence au sol.
- Un véhicule terrestre conduisible est généré dans le monde. Commande clavier : H pour entrer/sortir; déplacement avec WASD/flèches. Les boutons tactiles sont ajoutés.
- Une maison intérieure meublée est accessible en visant un bâtiment et en appuyant sur E; E permet de ressortir.
- L'herbe est générée à partir des pixels verts de l'orthophoto de Cap-Haïtien, plutôt que d'être placée uniformément sur les routes, les bâtiments et la mer.
- Des câbles électriques aériens sont ajoutés entre les poteaux présents dans le GLB de l'environnement.

## Ressources réutilisées
Les intérieurs utilisent les GLB déjà présents (lit, chaise plastique, ventilateur, gallon d'eau et télévision). Le paysage réutilise l'orthophoto, le modèle numérique de terrain, les bâtiments, les arbres, les bananiers, les poteaux, les marchés et les accessoires existants.

## Limites à ne pas masquer
- Le véhicule est actuellement un modèle procédural de jeu, pas un modèle automobile photoréaliste issu d'une image.
- L'intérieur est un premier intérieur haïtien meublé partagé; il n'existe pas encore un intérieur unique et fidèle pour chaque bâtiment.
- L'entrée se fait par ciblage du bâtiment et téléportation vers l'intérieur, pas encore par ouverture physique de chaque porte.
- Le filtrage d'herbe est une classification colorimétrique de l'orthophoto; une validation visuelle des limites exactes de végétation reste nécessaire.
- Les câbles sont des segments procéduraux reliant les poteaux identifiés dans le GLB; leur alignement visuel doit être vérifié en rendu.
- Les tests sur appareil Android, la fluidité réelle, les collisions de toutes les portes/intérieurs et la conduite sur terrain accidenté restent à effectuer.

## Contrôles automatiques
La CI importe le projet avec Godot 4.8, lance le menu et la scène de jeu, exécute le contrôle statique d'origine, puis contrôle les fonctions d'exploration et prépare un APK Android arm64 de débogage. Un APK n'est livrable que si l'export termine et que le fichier est présent et non vide.
