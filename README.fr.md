<div align="center">

<img src="assets/icon.png" width="128" alt="Icône de HandleMouse">

# HandleMouse

Gestes, boutons et défilement des Logitech MX Master sous macOS, même via Contrôle universel.

[![Dernière version](https://img.shields.io/github/v/release/kadirkorkmazz/handlemouse?label=version)](https://github.com/kadirkorkmazz/handlemouse/releases/latest)
[![Build](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)

[![Télécharger pour macOS](assets/download-fr.svg)](https://github.com/kadirkorkmazz/handlemouse/releases/latest/download/HandleMouse.zip)

macOS 13 ou ultérieur · puce Apple et Intel

[English](README.md) | [Deutsch](README.de.md) | [Español](README.es.md) | Français | [Türkçe](README.tr.md)

</div>

Une petite app macOS pour la barre des menus, destinée aux souris de la gamme Logitech MX Master utilisées avec Logi
Options+. Grâce à elle, les boutons et les molettes fonctionnent comme vous le voulez sur vos deux Mac, y compris celui
que vous atteignez via Contrôle universel.

Avec Contrôle universel, une seule souris peut servir sur deux Mac. Mais les réglages de Logi Options+ ne s’appliquent
que sur le Mac auquel la souris est connectée. Sur l’autre, le bouton du pouce et vos réglages de défilement ne
fonctionnent pas comme prévu. HandleMouse remplace Logi Options+ pour ces réglages : l’app s’exécute séparément sur
chaque Mac et traite les actions de la souris qui y arrivent. Les réglages se font dans HandleMouse, ils ne sont pas
repris de Logi Options+.

<img src="assets/settings-fr.png" width="400" alt="La fenêtre des réglages de HandleMouse">

## Fonctionnalités

- **Bouton du pouce :** maintenez-le et déplacez la souris vers la gauche, la droite, le haut ou le bas, ou cliquez
  simplement. Chacun peut avoir sa propre action. Par défaut, cela permet de changer d’espace et d’ouvrir Mission
  Control et App Exposé.
- **Boutons Suivant, Précédent et de la molette :** une action pour chacun.
- **Actions :** espaces, Mission Control, App Exposé, afficher le bureau, zoom intelligent, précédent et suivant, clic
  du milieu, touches multimédias et de volume, capture d’écran, ou tout raccourci clavier que vous enregistrez.
- **Molette :** sens, vitesse, défilement fluide, cran par cran ou rotation libre.
- **Molette du pouce :** sens et vitesse.
- En français, allemand, anglais, espagnol et turc.

Votre trackpad et vos autres souris ne sont pas concernés.

## Configuration requise

- macOS 13 ou ultérieur, sur puce Apple ou Intel
- Une souris de la gamme Logitech MX Master connectée en Bluetooth. Les récepteurs USB ne sont pas pris en charge.

## Installation

1. Téléchargez `HandleMouse.zip` depuis la page [Releases](https://github.com/kadirkorkmazz/handlemouse/releases),
   ouvrez le fichier et placez HandleMouse dans le dossier Applications.
2. Ouvrez HandleMouse. macOS demande s’il faut ouvrir une app téléchargée depuis Internet : cliquez sur **Ouvrir**.
3. Autorisez HandleMouse dans **Réglages Système > Confidentialité et sécurité > Accessibilité**. L’app se met à
   fonctionner d’elle-même.
4. Désactivez Logi Options+, comme décrit ci-dessous.

HandleMouse n’a pas d’icône dans le Dock. Cliquez sur son icône de souris dans la barre des menus pour accéder à
**Réglages** et à **Ouvrir avec la session**.

### Désactiver Logi Options+

Tant que Logi Options+ est en cours d’exécution, il prend le contrôle du bouton du pouce et HandleMouse ne le voit pas.
Fermer sa fenêtre ne suffit pas, car une partie continue de fonctionner en arrière-plan. Pour arrêter cette partie,
saisissez ceci dans le Terminal :

```
launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr
```

Elle revient au redémarrage du Mac. Si vous n’avez pas besoin de Logi Options+ pour autre chose, désinstallez-le.

Si vous utilisez une autre app qui modifie le défilement, comme LinearMouse, ne le modifiez que dans l’une des deux.

## Autorisations et confidentialité

- **Accessibilité** est nécessaire. macOS la demande parce que HandleMouse reçoit les actions de la souris et du
  clavier, les modifie et exécute des actions. Le clavier est concerné parce que le bouton du pouce se présente comme
  ⌘Tab.
- **Surveillance de l’entrée** peut être nécessaire uniquement pour choisir entre cran par cran et rotation libre, un
  réglage enregistré dans la souris elle-même. Si c’est le cas, la fenêtre des réglages l’indique.

Tout est traité sur votre Mac. HandleMouse n’enregistre ni ce que vous saisissez ni ce que vous faites, et ne contient
aucun code qui se connecte à Internet. L’app enregistre vos réglages et écrit de courtes notes dans le journal système
de macOS, par exemple l’action exécutée ou la connexion de la souris.

## Mise à jour

Quittez HandleMouse, remplacez l’app dans le dossier Applications, puis ouvrez-la.

## Désinstallation

1. Désactivez **Ouvrir avec la session** dans le menu de HandleMouse, puis quittez l’app.
2. Placez-la dans la corbeille.
3. Retirez-la de la liste Accessibilité et, si elle y figure, de Surveillance de l’entrée.
4. Pour supprimer aussi ses réglages, saisissez `defaults delete io.github.kadirkorkmazz.handlemouse` dans le Terminal.

## Limites

HandleMouse ne remplace pas le reste de Logi Options+, comme la vitesse du pointeur (DPI), le niveau de batterie ou les
mises à jour du firmware.

## Compiler depuis les sources

Xcode est nécessaire. La version 27.2 a été utilisée, les autres n’ont pas été essayées.

```
swift test
./build.sh
```

Si `swift test` ne trouve pas XCTest, ajoutez `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` devant.

`build.sh` crée `dist/HandleMouse.app` et `dist/HandleMouse.zip`. Il n’installe rien.
Sans certificat Developer ID, votre version est signée ad hoc et macOS redemande l’autorisation Accessibilité après
chaque compilation.

## Licence

[MIT](LICENSE). Certaines parties sont adaptées de [LinearMouse](THIRD_PARTY_NOTICES.md), également sous licence MIT.

Ce projet n’est affilié ni à Logitech ni à Apple.
