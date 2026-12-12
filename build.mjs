// build.mjs - Nak Wasabi Cust is built from the SA Hub tool "Customer Lead To Whatsapp" (sa-hub/wa-chat/index.html),
// so the two apps always have the same features, templates and phone-number logic.
// Usage:  node build.mjs [path-to-hub-wa-chat-index.html]
// Updates: edit the hub file, then run this script (writes index.html + sw.js here), commit and push BOTH repos.
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const hubFile = process.argv[2] || "D:/Claude File/SA_HUB/wa-chat/index.html";
let html = fs.readFileSync(hubFile, "utf8");

function swap(from, to) {
  const n = html.split(from).length - 1;
  if (n !== 1) throw new Error("Expected exactly one match for: " + from + " (found " + n + ")");
  html = html.replace(from, () => to);
}

swap('<meta name="theme-color" content="#f5f5f7">',
  '<meta name="theme-color" content="#f5f5f7">\n' +
  '<meta name="application-name" content="Nak Wasabi Cust">\n' +
  '<meta name="apple-mobile-web-app-title" content="Nak Wasabi Cust">\n' +
  '<meta name="apple-mobile-web-app-capable" content="yes">\n' +
  '<link rel="manifest" href="manifest.webmanifest">\n' +
  '<link rel="icon" href="icons/icon-192.png">\n' +
  '<link rel="apple-touch-icon" href="icons/apple-touch-icon.png">');
swap("<title>Customer Lead To Whatsapp</title>", "<title>Nak Wasabi Cust</title>");
swap("<h1>Customer Lead To Whatsapp.</h1>", "<h1>Nak Wasabi Cust.</h1>");
swap('<p class="eyebrow">SA Hub</p>', '<p class="eyebrow">Wan Jasni</p>');
swap('<script src="../drive.js"></script>', '<script src="drive.js"></script>');
swap("</body>", '<script>if ("serviceWorker" in navigator) navigator.serviceWorker.register("sw.js").catch(function () {});</script>\n</body>');

fs.writeFileSync(path.join(here, "index.html"), html);
/* Google Drive sync files come from SA Hub too, so a fix there reaches both apps */
const hubDir = path.dirname(path.dirname(hubFile));
const hubWa = path.dirname(hubFile);
fs.copyFileSync(path.join(hubDir, "drive.js"), path.join(here, "drive.js"));
fs.copyFileSync(path.join(hubWa, "wa-config.js"), path.join(here, "wa-config.js"));

const ver = "nwc-" + (() => { const h = crypto.createHash("sha1").update(html); for (const f of ["drive.js", "wa-config.js"]) h.update(fs.readFileSync(path.join(here, f))); for (const f of ["icon-192.png", "icon-512.png", "maskable-512.png", "apple-touch-icon.png"]) h.update(fs.readFileSync(path.join(here, "icons", f))); return h.digest("hex"); })().slice(0, 8);
fs.writeFileSync(path.join(here, "sw.js"),
`/* Offline cache for Nak Wasabi Cust. VERSION changes by itself whenever build.mjs produces a different index.html or icon. */
var VERSION = "${ver}";
var FILES = ["./", "index.html", "manifest.webmanifest", "icons/icon-192.png", "icons/icon-512.png", "icons/maskable-512.png", "icons/apple-touch-icon.png", "drive.js", "wa-config.js"];

self.addEventListener("install", function (e) {
  e.waitUntil(caches.open(VERSION).then(function (c) { return c.addAll(FILES); }).then(function () { return self.skipWaiting(); }));
});
self.addEventListener("activate", function (e) {
  e.waitUntil(caches.keys().then(function (keys) {
    return Promise.all(keys.filter(function (k) { return k !== VERSION; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});
self.addEventListener("fetch", function (e) {
  if (e.request.method !== "GET" || new URL(e.request.url).origin !== self.location.origin) return; /* never cache Google / Drive calls */
  /* network first so updates reach phones at once; the cache is the offline fallback */
  e.respondWith(fetch(e.request, { cache: "no-cache" }).then(function (res) {
    var copy = res.clone();
    caches.open(VERSION).then(function (c) { c.put(e.request, copy); });
    return res;
  }).catch(function () {
    return caches.match(e.request, { ignoreSearch: true }).then(function (hit) { return hit || caches.match("index.html"); });
  }));
});
`);
console.log("built index.html + sw.js (" + ver + ") from " + hubFile);
