# Photo Classifier (starter)

A Flutter app that recognises objects in 10 photos with an on-device MobileNetV2 TFLite model.

**Known issue:** while it classifies, the screen freezes. The spinner stops and the list can't be scrolled.

## Run

```bash
bash tool/download_models.sh                    # models + labels into assets/models/
bash tool/prepare_photos.sh ~/Desktop/raw_photos  # 10 photos into assets/photos/
flutter pub get
flutter run --profile                           # on a real phone
```
