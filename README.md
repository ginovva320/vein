# Vein

A live view of everything on your MQTT broker, in the browser. Written in [Blood](https://github.com/anomalyco/blood), server and page alike.

Vein holds one connection to the broker, subscribes to every topic, and streams what it hears to any number of browser tabs. It only listens: it has no code for publishing.

- An ECG strip with one beat for each quarter second that had messages
- A topic tree with the latest value of each topic. Filter it by text or by an MQTT pattern such as `home/+/temp`
- JSON with the changed values marked, images shown as images, and charts of any number
- The last 200 messages of each topic, and the broker's own statistics
- Settings for 12-hour or 24-hour time, light or dark, and the broker's statistics, kept in your browser
- Desktop and phone, keyboard navigation (`/` to filter)

## Run it

```yaml
services:
  vein:
    build: .
    restart: unless-stopped
    mem_limit: 256m
    ports:
      - 127.0.0.1:8080:8080
    environment:
      MQTT_HOST: mosquitto   # any host name the container can reach
```

Then open <http://localhost:8080>.

**Vein has no login.** Anyone who can open the page can read every message on the broker, so keep it on a private network or behind a proxy that signs people in.

| Variable | Default | |
| --- | --- | --- |
| `MQTT_HOST` | `mosquitto` in the image | Broker host |
| `MQTT_PORT` | `1883` | Broker port |
| `MQTT_USERNAME`, `MQTT_PASSWORD` | none | Broker login |
| `HISTORY_MB` | `64` | Memory for payloads and history |
| `PORT` | `8080` | Port for the page |

## Limits

- The broker must speak MQTT 5. TLS connections to the broker are not supported yet.
- History is kept in memory and is gone after a restart: at most 20,000 topics, with 200 messages or 64 KB each, and 64 MB in total (`HISTORY_MB`). When that is full, the oldest messages go first, whichever topic they are from.
- Set a memory limit on the container as well, about four times `HISTORY_MB`.
- The image builds for x86-64 only. Blood is still pre-alpha, and [blood-web](https://github.com/anomalyco/blood-web), which draws the page, is experimental. Both are pinned to one version.
- Behind a reverse proxy, do not buffer `/api/stream`.

## Develop

Only Docker is needed. The compiler runs in a container.

```sh
./dev.sh check
./dev.sh test vein
./dev.sh test page
docker build -t vein .
```

- `server/`: the MQTT 5 codec, the broker connection, the memory of every topic, and the HTTP server.
- `page/`: the page, compiled to WebAssembly with blood-web.
- `wire/`: the messages the two exchange.
- `static/`: the HTML shell, stylesheet, fonts, and blood-web's runtime. `stream.js` opens the event stream, copies to the clipboard and scrolls a row into view; `theme.js` applies a chosen theme before the first paint.

`blood-dom.min.js` and `blood-canvas2d.min.js` must come from the same blood-web commit that `page/package.blood` names.

## License

MIT, see [LICENSE](LICENSE). The fonts, Martian Mono and Schibsted Grotesk, are under the SIL Open Font License. blood-web's runtime is MIT. Their licence texts are next to them in `static/`.
