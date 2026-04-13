
# ESPHome project: ESP32 32E + écran 240×320

Ce dépôt contient une configuration ESPHome prête à l'emploi pour un ESP32 (nommé `ESP Salon`) avec un écran 240×320.
La configuration a déjà été adaptée pour : SPI (CLK=GPIO18, MOSI=GPIO23, MISO=GPIO19), écran `ILI9341` via la plateforme `ili9xxx`, et `board: esp32dev`.

Le composant prévue est un Cheap Yellow Display Board – CYD (ESP32-2432S028R)

Fichiers importants
- `esp32_32e_lcd.yaml` — configuration ESPHome principale (réseau, display, switches, touchscreen exemples commentés).
- `secrets.yaml` — fichier gitignored pour stocker les informations sensibles (Wi‑Fi, clés). NE LE COMMETTEZ PAS.
- `flash.fish` — script fish pour valider/compiler/flasher facilement.
- `.gitignore` — ignore `secrets.yaml` et artefacts de build.

Secrets (sécurité)

Les valeurs sensibles (SSID Wi‑Fi, mot de passe, clé de chiffrement API, mot de passe OTA) sont **déplacées** vers `secrets.yaml` et référencées depuis `esp32_32e_lcd.yaml` avec la directive `!secret` d'ESPHome.

Le fichier `secrets.yaml` a été créé et il est déjà présent dans `.gitignore`. Remplissez-le avec vos vraies valeurs. Exemple (NE PAS COMMITTER) :

```yaml
# secrets.yaml
wifi_ssid: "Votre_SSID"
wifi_password: "Votre_MotDePasse"
fallback_ap_password: "MotDePasseAP"
api_encryption_key: "CLE_API_HOME_ASSISTANT"
ota_password: "MOT_DE_PASSE_OTA"
```

Après avoir rempli `secrets.yaml`, `esp32_32e_lcd.yaml` utilisera automatiquement ces valeurs lors de la compilation.

Flash / build (fish)

1) Rendre le script exécutable (si nécessaire) :

```fish
chmod +x ./flash.fish
```

2) Valider la configuration :

```fish
esphome config ./esp32_32e_lcd.yaml
```

3) Compiler et flasher via USB (détection automatique du port) :

```fish
./flash.fish run
# ou préciser explicitement le port:
./flash.fish run /dev/ttyUSB0
```

4) Compiler seulement :

```fish
./flash.fish compile
```

Touchscreen

- Le fichier `esp32_32e_lcd.yaml` contient des exemples commentés pour XPT2046 (résistif)

Home Assistant version BETA

La configuration expose 4 `switch` template momentary qui apparaîtront dans Home Assistant après démarrage de l'ESP :


Exemples d'automatisations (à coller dans votre configuration Home Assistant) :

```yaml
alias: ESP LCD -> light On
trigger:
   - platform: state
      entity_id: switch.esp_sw_1
      to: 'on'
action:
   - service: light.turn_on
      target:
         entity_id: light.VOTRE_LAMPE
```


Remplacez `light.VOTRE_LAMPE` par l'`entity_id` de votre ampoule Hue (ex: `light.salon_hue`).

Dépannage rapide

- Si PlatformIO/ESP-IDF manque des fragments, supprimez et laissez PlatformIO retélécharger :

```fish
rm -rf ~/.platformio/packages/framework-espidf
platformio update
```

- Si vous avez un problème de permission sur `/dev/ttyUSB*`, ajoutez votre utilisateur au groupe propriétaire du périphérique ou créez une règle udev. Exemple :

```fish
sudo usermod -a -G plugdev (whoami)
```

Synchornisation : 
une fois le board flashé lancé et connecté au wifi, il faut aller dans l'interface de home assistant, il trouvera un nouveau dispositif ESPHome, lors de l'ajout, il demandera la clef secrete indiqué dans api_encryption_key Une fois ajouter, vous verrez l'état des switch et vous pourrez les configurer comme vous voulez.


A venir : 

- Synchronisation d'état lors de l'allumage
- Upgrade de la librairie graphique vers LVGL