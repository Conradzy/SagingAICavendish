/// Model input size (MobileNetV2 / EfficientNetB0 training).
const int kScanInputSize = 224;

/// Square guide size as a fraction of the preview viewport (must match [ScanFrameOverlay]).
const double kScanFrameFraction = 0.78;

/// Max edge length for saved scan crops (model still resizes to 224 at inference).
const int kScanCropMaxPixels = 1024;
