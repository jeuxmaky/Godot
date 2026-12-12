# Parachute 3D — Battle Royale Haïti

Source Godot 4.8 du parachute noir/rouge : voile segmentée, emblème couronne, suspentes, harnais et sac. Le pack de livraison contient le GLB compilé.

- Scène : `scenes/parachute.tscn`
- Contrôleur : `scripts/parachute_controller.gd`
- Modèle livré : `assets/battle_royale_haiti_parachute.glb` (dans l'archive ZIP)
- Contrôle : `deploy()`, `fold()`, `steer(Vector2)`, `set_wind(Vector3)`, `get_glide_velocity()`

Le contrôleur anime le déploiement, le balancement, la réponse au vent et l'inclinaison au pilotage. `get_glide_velocity()` est une vitesse indicative à intégrer au CharacterBody3D ; il ne remplace pas la physique/collision du joueur.

Import Godot 4.8 et test Android restent à effectuer dans le moteur. Le dépôt conserve les sources ; l'archive de livraison contient aussi le modèle GLB binaire.
