# Better Be Great

[Drei Animationen im Browser ansehen](https://ingo-eichhorst.github.io/better-be-great/)

Wie verändert sich die Welt, wenn künstliche Intelligenz ins Zentrum rückt? Drei Animationen erzählen diesen Wandel in je 60 Sekunden. Der Browser berechnet Bild und Musik aus Code. Mit **Abspielen** beginnt die Wiedergabe mit Ton.

[![Better Be Great mit der vernetzten Erde](docs/vorschau.jpg)](https://ingo-eichhorst.github.io/better-be-great/)

## Versionen und Dateigrößen

| Version | Größe der HTML-Datei | Inhalt |
|---|---:|---|
| [Synapse](https://ingo-eichhorst.github.io/better-be-great/synapse.html) | 68.323 Byte | Iris, Nervennetz, KI-Chip und vernetzte Erde |
| [Resonanz](https://ingo-eichhorst.github.io/better-be-great/resonanz.html) | 51.433 Byte | Wellen, Doppelhelix und KI-Kern |
| [Orbit](https://ingo-eichhorst.github.io/better-be-great/orbit.html) | 50.790 Byte | Spiralwirbel, Gitter und Umlaufbahnen |
| [Alle drei](https://ingo-eichhorst.github.io/better-be-great/) | 73.916 Byte | Gemeinsamer Player mit Szenenauswahl |

Die Größen gelten für die vollständigen HTML-Dateien vor der HTTP-Kompression. Jede Datei enthält den Player, die Grafikprogramme, die Musikdaten und beide WebAssembly-Module. Die gemeinsame Seite nutzt einen Teil des Codes für alle drei Animationen. Das Vorschaubild für geteilte Links gehört nicht zur Wiedergabe.

## Abspielen und teilen

Öffne eine Version aus der Tabelle. Für die Offline-Wiedergabe genügt die jeweilige HTML-Datei aus dem Ordner `docs`. Die gemeinsame Seite unterstützt auch die direkten Links [#synapse](https://ingo-eichhorst.github.io/better-be-great/#synapse), [#resonanz](https://ingo-eichhorst.github.io/better-be-great/#resonanz) und [#orbit](https://ingo-eichhorst.github.io/better-be-great/#orbit).

- Die Leertaste pausiert die Wiedergabe oder setzt sie fort.
- Die Pfeiltasten springen fünf Sekunden vor oder zurück.
- M schaltet den Ton um. F schaltet zwischen Fenster und Vollbild um.
- Escape führt zur Startansicht zurück.

## In eine Website einbetten

```html
<iframe
  src="https://ingo-eichhorst.github.io/better-be-great/"
  title="Better Be Great – Eine Welt im Wandel"
  style="display:block;width:100%;aspect-ratio:16/9;border:0"
  allow="fullscreen">
</iframe>
```

Für eine Einzelversion setze die entsprechende Adresse aus der Tabelle in das Attribut `src` ein.

## Technik

WebAssembly erzeugt die Musik und steuert den Bildaufbau. WebGL 2 berechnet Licht und Bewegung auf der Grafikkarte. Die Uhr von Web Audio hält Bild und Ton synchron. Bei geringer Grafikleistung reduziert der Player die Auflösung und die Anzahl der Partikel.

Der Ordner `src` enthält die Szenen, die Küstenlinien, die Musikdaten und den Synthesizer. Das Skript `web/build.py` übersetzt die Metal-Grafikfunktionen in GLSL für WebGL 2. Es baut die WebAssembly-Module aus C und bettet sie in die HTML-Dateien ein.

## Neu bauen

Du benötigst Python 3 und Zig 0.13.0. Wenn Zig nicht im Suchpfad liegt, setze die Umgebungsvariable `ZIG` auf die ausführbare Datei. Starte im Hauptordner des Repositorys diese Befehle.

```sh
python3 web/build.py
wc -c docs/*.html
```

Das Skript aktualisiert die HTML-Dateien und die Größenangaben in der Tabelle. GitHub Pages veröffentlicht den Ordner `docs` aus dem Branch `main`.
