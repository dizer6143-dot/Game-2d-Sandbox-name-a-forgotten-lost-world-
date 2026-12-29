<div align="center">

# 🌍 A Forgotten Lost World

**Jeu sandbox 2D avec exploration, ressources, ennemis, équipement et survie.**

[🇺🇸/🇬🇧 English](README.md) | [🇫🇷 Français](README.fr.md) | [🇷🇺 Русский язык](README.ru.md)

</div>

## À propos

A Forgotten Lost World est un jeu sandbox 2D indépendant développé avec Godot Engine. Explorez des zones forestières et souterraines, récupérez des ressources, affrontez des ennemis, trouvez des coffres et construisez avec des blocs.

## Fonctionnalités v0.8

- Génération procédurale du terrain avec des plantes et des arbres.
- Le personnage, les ennemis et les coffres apparaissent au-dessus de la surface générée.
- Liste des mondes sauvegardés et création de mondes avec graine facultative.
- Suppression des mondes avec confirmation.
- Sauvegarde automatique et menu pause avec Échap pour sauvegarder et revenir au menu.

## Fonctionnalités v0.7

- Monde étendu avec zones forestières et cavernes.
- Variantes d'ennemis, coffres et ressources souterraines.
- Collecte, placement et retrait de blocs.
- Arme, inventaire, objets et équipements existants.
- Animations de course, saut et mort.
- Mort lorsque la santé atteint zéro ou lors d'une chute hors du monde.
- Écran plein écran avec art ASCII original, `YOU DIED`, Recommencer et Menu principal.
- Interface disponible en anglais, russe et français.
- Menu principal et écran de mort adaptés aux écrans larges avec des conteneurs centrés.
- La réplique dans l'art ASCII change automatiquement en anglais, russe ou français.
- La réplique conserve la largeur de la ligne originale sans modifier la géométrie ASCII décorative.
- Carte, relief, surface et position de départ exactement restaurés depuis v0.6.
- Tutoriel au premier lancement avec option Passer et possibilité de le relancer dans les paramètres.
- Résolutions 1920×1080 et 2560×1440, modes fenêtre et échelle de l'interface.

## Contrôles

- A/D ou flèches gauche/droite : déplacement horizontal.
- W/flèche haut : déplacement vers le haut ou saut.
- S/flèche bas : descente rapide.
- Espace : saut.
- E : inventaire.
- Clic gauche : attaque.
- Clic droit : placement d'un bloc.
- Q : retrait d'un bloc proche.

## Téléchargement

Téléchargez les archives depuis la page Releases GitHub :

- Windows : `A_Forgotten_Lost_World_v0.8.1_Windows.zip`
- Linux : `A_Forgotten_Lost_World_v0.8.1_Linux.zip`

Chaque archive contient son lanceur, `start_windows.bat` ou `start_linux.sh`, ainsi que l'exécutable.

## Lancement depuis les sources

Godot Engine 4.7 ou compatible est requis :

```bash
godot --path .
```

Sous Linux, le script `./start_linux.sh` peut lancer une build ou le projet source.

Pour stocker localement les visuels de l'écran d'accueil, créez le dossier `splash_screen/` à la racine du projet. Git ignore ce dossier et son contenu n'est pas inclus dans les versions publiées.

## Fonctionnalités v0.8.1

- Confirmation avant la suppression d'un monde sauvegardé.
- Versions Linux et Windows mises à jour.

## Licence

GNU GPL v3.0 — voir [`LICENSE`](LICENSE).
