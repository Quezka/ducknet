# 🦆 DuckNet

Un'alternativa (giocosa) a HTTP: protocollo **DUCK/1**, indirizzi `duck://nome.duck`, DNS suo
(`dns.quezka.uk`) e tunnel suoi. Solo libreria standard di Python, nessuna dipendenza.

## Come funziona

```
 browser ──DNS (HTTPS)──▶ dns.quezka.uk   «dov'è pippo.duck?»  →  IP del relay
 browser ──QUACK pippo.duck /──▶ relay ◀──tunnel── host (dietro NAT, nessuna porta aperta)
```

- **DNS** (`ducknet dns`): risolve solo i `.duck` registrati (gli altri nomi: REFUSED, quindi niente
  open resolver). Tutti puntano al relay. Da Internet si interroga via DNS-over-HTTPS
  (`https://dns.quezka.uk/dns-query`, dietro il tunnel Cloudflare); in LAN anche su UDP.
- **Relay** (`ducknet relay`, porta 4343): l'unica porta aperta del server. Fa da tubo tra visitatore e host.
- **Host** (`ducknet host`): chi pubblica un sito si *posa* sul relay con una connessione in uscita
  (tunnel inverso, come ngrok/frp): per ogni visita il relay avvisa, l'host apre una connessione
  `FETCH` e il relay la incolla al visitatore. Così un solo server fisico basta per ospitare molti siti.
- **Registro** (`ducks.json`): nomi e hash dei segreti, condiviso da DNS e relay.

## Il protocollo DUCK/1

```
QUACK pippo.duck /pagina.html          DUCK/1 200 QUACK
content-length: 0                      content-type: text/html; charset=utf-8
                                       content-length: 14

                                       <h1>quack</h1>
```

Una connessione = una richiesta. Codici: 104 PAPERA-IN-PERMESSO (nella cartella del sito c'è un file `.permesso`), 200 QUACK, 400 QUACK-ATTO, 404 NESSUNA-PAPERA, 418 SONO-UNA-TEIERA (chiedi `/caffe`),
502 STAGNO-ASCIUTTO (l'host non risponde), 503 PAPERA-ASSENTE (esiste ma è offline).

## Documentazione

- [Il protocollo DUCK/1](docs/protocollo.md)
- [Architettura, sicurezza e limiti](docs/architettura.md)
- [Installazione sul server](docs/installazione.md)
- [Stagno, il browser](docs/browser.md)

## Provarlo in locale

```sh
python3 -m ducknet register pippo.duck          # stampa DUCKNET_SECRET=...
python3 -m ducknet dns --relay-ip 127.0.0.1 --port 5353 &
python3 -m ducknet relay &
DUCKNET_SECRET=... python3 -m ducknet host pippo.duck example-site --relay 127.0.0.1 &
python3 -m ducknet get duck://pippo.duck/ --dns 127.0.0.1 --dns-port 5353
```

Test: `python3 -m unittest discover -s tests` (i test del browser servono PySide6; senza, installa con `.[browser]`)

## Mettere online (server di casa)

1. `dns.quezka.uk` passa da un tunnel Cloudflare verso `http://<server>:8053` (DNS-over-HTTPS).
2. Sul router: inoltra solo **TCP 4343** (relay) al server.
3. Copia il progetto in `/opt/ducknet`, crea l'utente `ducknet`, `/var/lib/ducknet/`,
   `/etc/ducknet/ducknet.env` (vedi `deploy/`), installa le due unit systemd.
4. Registra i nomi sul server: `python3 -m ducknet register nome.duck --registry /var/lib/ducknet/ducks.json`.
5. Chi ospita un sito, da dove vuole: `DUCKNET_SECRET=... ducknet host nome.duck ./cartella` (trova il relay chiedendo il proprio nome al DNS).

## Stagno, il browser

Un browser nativo con barra degli indirizzi, schede, tema chiaro/scuro, italiano/russo/inglese e
tanti meme. Dalla 0.10 è scritto in Rust ([suite-rs](https://github.com/Quezka/suite-rs), `crates/stagno`) e usa il
motore web del sistema (WebKitGTK su Linux, WebView2 su Windows): il `.deb` e l'installer Windows sono nelle
[release](https://github.com/Quezka/ducknet/releases), o si installa con Quay. Il vecchio browser Python in `stagno/`
è congelato alla 0.9; `./install.sh` installa ancora quello, **solo per l'utente**, senza root
(vedi [docs/browser.md](docs/browser.md)). Dal sorgente Rust:

```sh
git clone https://github.com/Quezka/suite-rs && cd suite-rs
cargo run --release -p stagno -- duck://pippo.duck/
```

Il browser Python:

```sh
./install.sh
stagno duck://pippo.duck/
```

## Limiti attuali, da sapere

- **Niente cifratura**: il segreto dell'host e il traffico viaggiano in chiaro. Prossimo passo: TLS sul relay.
- Il browser deve usare per forza il nostro DNS (nessun sistema DNS normale conosce `.duck`).
- Nessun limite di banda/connessioni per host, e un solo host per nome.
