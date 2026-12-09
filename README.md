# FPS Unlock - Drunken Goddess Reflux

Débloqueur de FPS simple pour **Drunken Goddess Reflux** (PUKEY GODDESS SHOT TRICK) sur Steam.

## Utilisation (1 clic)

1. **Lance le jeu une fois** puis quitte-le (pour créer les fichiers de config).
2. Double-clique sur **`FPS_Unlock_DrunkenGoddess.bat`**.
3. C’est tout. Le script :
   - Trouve Steam et le jeu automatiquement
   - Fait un backup des configs
   - Met `FrameRateLimit=0` et désactive le VSync
   - Ajoute les réglages Unreal Engine pour uncaper le framerate

## Si le jeu remet 60 FPS

Relance le script avec l’option lecture seule :

```bat
FPS_Unlock_DrunkenGoddess.bat -ReadOnly
```

## Vérification

- Active le compteur FPS dans Steam (Paramètres → En jeu → Compteur d’images par seconde)
- Déplace-toi dans le bar pour voir la différence

## Annuler

Les backups sont dans le dossier de config du jeu (`%LOCALAPPDATA%\NomDuProjet\Saved\Config\Windows\backup_fps_...`). Recopie les fichiers `.ini` depuis le backup.

## Notes

- Fonctionne avec Unreal Engine 5.
- Les modifications sont dans tes fichiers utilisateur (AppData), donc elles persistent aux redémarrages.
- Après une grosse mise à jour Steam, relance simplement le script si besoin.
- Si quelque chose tourne trop vite, limite à 120/144 FPS via le panneau NVIDIA.

---

Créé pour rendre le bar plus fluide. Profite bien du jeu !
