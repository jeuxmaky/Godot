# Battle Royale Haïti — développement

Ce dossier isole le travail Battle Royale Haïti dans une branche dédiée. Il ne remplace pas le projet existant sur `main`.

## État de référence

- Moteur cible : Godot 4.8
- Plateforme : Android en priorité, orientation paysage
- Partie : 20 combattants (Mikaël + 19 bots)
- Zone initiale : Cap-Haïtien
- Version de référence du projet : 0.9.0
- Archive complète vérifiée : [Battle_Royale_Haiti_Godot48_v0.9.0.zip](https://cdn.creativeclaw.co/u/06f4fc34/zips/34dc5b61-e7ec-400a-9a59-c7605b21df90.zip)

## Pipeline d'assets déjà réalisé

- 24 images concept originales répertoriées dans `asset-manifest.json`.
- Un modèle 3D GLB de Mikaël converti depuis son concept, avec rig humain de 52 os et 4 440 sommets.
- Une copie GLB non riggée conservée comme sauvegarde.
- Animations procédurales intégrées côté Godot : idle, marche/course, chute libre, position parachute et recul de tir.
- Import Godot 4.8 et lancement headless des scènes menu et gameplay validés pour la version 0.9.0.

## Limites connues — ne pas masquer

- Les 24 concepts ne sont pas encore « des centaines ».
- Seul Mikaël a été converti en personnage 3D riggé ; les autres concepts ne sont pas encore des modèles 3D.
- Le GLB de Mikaël ne contient pas encore de clips d'animation préenregistrés : les poses sont procédurales.
- Les bots, les attaches d'armes, les véhicules et les bâtiments doivent encore recevoir leurs modèles/animations définitifs.
- Export APK Android, essai sur appareil réel, mesure FPS/mémoire/température et revue visuelle en jeu : non réalisés pour v0.9.0.

## Prochaines étapes techniques

1. Convertir les concepts prioritaires en modèles 3D (ennemis, armes, objets de soin, véhicules, bâtiments).
2. Produire des clips d'animation réutilisables et vérifier le retargeting du squelette.
3. Intégrer les modèles dans Godot avec collisions, LOD, matériaux mobiles et sockets d'armes.
4. Remplacer les capsules des bots et vérifier leur navigation/animation.
5. Exécuter tests Godot, export Android et tests sur appareil avant toute déclaration de version jouable.

## Ressources

- Modèle Mikaël riggé : https://cdn.creativeclaw.co/u/06f4fc34/3d-models/34410c1c-8f14-4e4a-964e-30546925ebc4.glb
- Modèle Mikaël non riggé : https://cdn.creativeclaw.co/u/06f4fc34/3d-models/8bb54179-3a98-417b-80ff-7c5d1bad8ad7.glb
- Archive v0.9.0 : lien ci-dessus
