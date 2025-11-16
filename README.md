# Get-Uptime.ps1

Retourne l'uptime (durée depuis le dernier démarrage) d'un serveur Windows local ou distant et affiche des informations lisibles et structurées.

## Description

Get-Uptime.ps1 interroge Win32_OperatingSystem pour obtenir la date/heure du dernier démarrage et calcule l'uptime. Le script supporte :
- interrogation d'une ou plusieurs machines via `-ComputerName`
- utilisation d'identifiants (`-Credential`) pour les connexions à distance

La sortie est un objet PowerShell ([PSCustomObject]) contenant les champs détaillés (ComputerName, LastBootUp, Days, Hours, Minutes, Seconds, TotalDays, TotalHours, UptimeString).

## Pré-requis

- Windows PowerShell 3.0+ (Get-CimInstance est disponible depuis PS 3.0). Fonctionne aussi dans PowerShell 7+.
- Pour l'interrogation distante :
  - Accès administratif ou droits suffisants sur la machine distante.
  - WinRM/CIM configuré et pare-feu autorisant les connexions (selon votre environnement : DCOM/Remote Registry/WinRM).
  - Si nécessaire : activer WinRM sur la cible (ex. `Enable-PSRemoting -Force`) et configurer la stratégie réseau et pare‑feu.

## Installation

1. Copier `Get-Uptime.ps1` dans le répertoire souhaité du projet ou sur la machine d'exécution.
2. (Optionnel) Marquer le script exécutable si vos politiques d'exécution sont restrictives :
   - Exécuter en tant qu'administrateur : `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

## Usage

Exemples d'utilisation depuis un terminal PowerShell (lancer depuis le dossier contenant `Get-Uptime.ps1`):

- Interroger la machine locale :
  ```
  .\Get-Uptime.ps1
  ```

- Interroger plusieurs machines :
  ```
  .\Get-Uptime.ps1 -ComputerName Server01,Server02
  ```

- Interroger une machine distante avec des identifiants séparés :
  ```
  $cred = Get-Credential
  .\Get-Uptime.ps1 -ComputerName Server01 -Credential $cred
  ```

- Exporter la sortie en JSON :
  ```
  .\Get-Uptime.ps1 -ComputerName Server01 | ConvertTo-Json -Depth 3 > uptime-server01.json
  ```

- Afficher sous forme de tableau lisible :
  ```
  .\Get-Uptime.ps1 | Format-Table ComputerName, UptimeString, TotalDays -AutoSize
  ```

## Description des champs de sortie

La commande renvoie un objet avec les champs suivants :

- ComputerName : nom de la machine interrogée
- LastBootUp : date/heure du dernier démarrage (DateTime)
- Days, Hours, Minutes, Seconds : composantes de la durée d'uptime
- TotalDays, TotalHours : uptime total en jours/heures (arrondi)
- UptimeString : chaîne lisible, ex. `12j 5h 23m 12s`

## Résolution des problèmes courants

- Erreur d'accès à distance / accès refusé :
  - Vérifiez que l'utilisateur a des droits administratifs sur la machine distante.
  - Assurez-vous que la machine distante autorise les connexions CIM/WinRM et que le pare-feu autorise le trafic.
- Erreurs liées à WinRM :
  - Sur la machine distante, exécuter `Enable-PSRemoting -Force` en administrateur ou configurer WinRM via votre outillage de gestion.
- Si `Get-CimInstance` échoue en mode DCOM dans certains environnements, envisagez d'utiliser une session CIM avec WSMan (New-CimSession) et adapter la logique du script si nécessaire.

## Exemple de sortie (exemple JSON)

```json
{
  "ComputerName": "SERVER01",
  "LastBootUp": "2025-11-15T08:12:34.0000000Z",
  "Days": 1,
  "Hours": 2,
  "Minutes": 45,
  "Seconds": 12,
  "TotalDays": 1.1141,
  "TotalHours": 26.7384,
  "UptimeString": "1j 2h 45m 12s"
}
```

## Bonne pratiques

- Exécuter le script depuis un compte ayant les droits requis.
- Pour des audits automatisés, pipeline CI/CD ou inventaires, exporter la sortie en JSON et traiter ensuite avec vos outils (Elastic, Splunk, base de données, etc.).
- Protéger les identifiants et éviter de stocker des mots de passe en clair ; préférez `Get-Credential` et les mécanismes secrets de votre plateforme.

## Licence

Ce projet peut être distribué sous la licence MIT. Dites‑moi si vous souhaitez que j'ajoute un fichier `LICENSE` avec le texte MIT.

## Contribuer

Les pull requests sont bienvenues. Pour des modifications importantes, ouvrez d'abord une issue pour discuter du changement.

## Auteur

LeMika06 — script initial et README
