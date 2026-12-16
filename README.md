# ha-addons

Personal Home Assistant add-on repository. Build files only; no secrets.

## waha

Runs the upstream [devlikeapro/waha](https://github.com/devlikeapro/waha) image (GOWS engine), pinned by digest.
No host ports; dashboard and Swagger disabled. On first start it generates an API key and a random webhook id
in `/share/waha/` (mode 600), which Home Assistant reads. Nothing third-party sits between HA and upstream WAHA.

Uses an unofficial WhatsApp client: against WhatsApp's terms, with account-ban risk.
