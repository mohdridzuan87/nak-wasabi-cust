# Nak Wasabi Cust

Phone app (PWA) for Wan Jasni, Toyota Sales Advisor: paste a customer phone number in any format, pick the lead source
(Sales Admin, TikTok, FB, IG, Threads), the greeting (Muslim / Non-Muslim) and the language (Malay / English), and open
the WhatsApp chat with the first message already filled in. Every message can be edited by typing, and edits are saved on the device.

Live: https://mohdridzuan87.github.io/nak-wasabi-cust/

## One source, two apps

This app is the same tool as **Customer Lead To Whatsapp** inside SA Hub (`sa-hub/wa-chat/index.html`).
`index.html` and `sw.js` here are **generated** from the SA Hub file by `build.mjs` (only the title, heading, manifest/icon
links and service-worker registration differ). Do not edit `index.html` here by hand.

To change the tool, update both:

1. Edit `wa-chat/index.html` in the `sa-hub` repo and bump its `sw.js` cache version.
2. Run `node build.mjs` in this folder (it reads `D:/Claude File/SA_HUB/wa-chat/index.html`).
3. Commit and push both repos (`sa-hub` and `nak-wasabi-cust`).

`tools/make-icons.ps1` redraws the icons in `icons/`.

## Google Drive sync

The Drive button (top right) signs in with Google and keeps the leads log and edited messages in the file
`Data Lead To Whatsapp` inside the Drive folder `SA Hub Data` (the same folder as the SA Hub files).
Both apps use the same file, so a phone, the SA Hub and Nak Wasabi Cust all show the same numbers.
`build.mjs` copies `drive.js` (from SA Hub) and `wa-config.js` (from `sa-hub/wa-chat/`) into this repo.
