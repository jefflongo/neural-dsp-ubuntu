# Nerual DSP on Ubuntu

This is a guide to use Neural DSP on Ubuntu using Wine.

1. Run the script `./ndsp.sh`, optionally setting `WINEPREFIX`, to set up Wine.
1. Install [iLok Manager](https://www.ilok.com/#!home) by running the script `ilok.sh <path/to/LicenseSupport.exe>` or running the [legacy installer](https://www.ilok.com/#!resource/legacy).
1. Install your [Neural DSP](https://neuraldsp.com/downloads) plugin and activate your license.
1. Configure sample rate and buffer size in `pipeasio-settings`.
    - If you experience xruns consider enabling the "Real-time audio thread (experimental)" option.
1. Run the standalone plugin app with Wine.
