# Block-Schmiede KI

Eine Werkstatt für Minecraft: Beschreibe einen **Shader**, eine **Fabric-Mod** oder ein **Datapack**, und die KI baut alle Dateien, prüft sie und packt sie als ZIP.

**Ausprobieren:** https://mikkel-thiemann.github.io/block-schmiede/

## Was die Seite kann

- **Eigene KI:** Ein Programmier-Sprachmodell (Qwen2.5-Coder, klein/mittel/gross) läuft auf deinem Computer. Kein Konto, keine Kosten, offline.
  - **Mit Ollama (empfohlen, schnell):** Einmal `ki-einrichten.bat` doppelklicken. Das installiert Ollama, erlaubt der Webseite den Zugriff und lädt das Gehirn. Danach immer mit `Block-Schmiede.bat` starten: Die Seite läuft dann auf `http://localhost:8790` und findet Ollama ohne Extra-Erlaubnis. (Auf der GitHub-Seite fragt Chrome zuerst, ob die Seite auf das lokale Netzwerk zugreifen darf.)
  - **Ohne Ollama:** Die KI läuft im Browser über WebGPU (Chrome oder Edge). Auf manchen Laptops ist das sehr langsam – der Knopf „Geschwindigkeit testen“ zeigt, wie lange ein Projekt dauern würde.
- **Auftrags-Prüfung:** Die Seite liest aus deiner Beschreibung ab, was drin sein muss (z.B. Wasser, Nebel, Schwert, Rezept, Zähler) und prüft danach, ob es wirklich gebaut wurde. Fehlt etwas, baut die Selbstreparatur es nach.
- **Mod- und Datapack-Baukasten:** Auch hier entwirft die KI nur den Inhalt (Items, Essen, Werkzeuge, Blöcke, Erze, Rezepte bzw. Begrüssung, Zähler, Effekte, Mob-Ausrüstung, Trigger, Spielregeln). Die Werkstatt schreibt Java-Code, JSON und Befehle passend zur Minecraft-Version und malt die Pixel-Texturen selbst. Mit dem 14B-Gehirn etwa 2–3 Minuten.
- **Shader-Baukasten (Standard für Shader):** Die KI entwirft nur, welche Effekte rein sollen und wie stark (Wellen, Nebel, Wind, Himmel, Comic, Farben, Leuchten). Die Werkstatt baut daraus mit geprüften Bausteinen alle Dateien. Das ist schnell (mit dem 14B-Gehirn etwa 2–3 Minuten), lässt sich immer übersetzen, und jeder Wert wird ein Schieberegler im Spiel.
- **Wirkungs-Messung:** Die Seite vergleicht die Mini-Welt mit und ohne Shader. Verändert ein Shader fast nichts, gilt das als Fehler.
- **Shader-Doktor und Schleifen-Wächter:** Fehlende Anmeldungen ergänzt die Werkstatt selbst; hängt die KI in einer Endlosschleife, wird sie gestoppt.
- **Wissensbibliothek:** Geprüfte Bausteine für jede Minecraft-Version (Items, Blöcke, Essen, Werkzeuge, Rezepte, Erz-Erzeugung, Shader für Wasser, Wind, Nebel, Himmel, Schatten, Comic-Look, Datapack-Zähler, Trigger und mehr). Die KI sucht sich passend zum Auftrag die richtigen heraus.
- **Gründlich-Modus:** Die KI plant zuerst alle Dateien und schreibt dann jede einzeln, mit den schon fertigen Dateien vor Augen.
- **Selbstreparatur:** Nach dem Bauen prüft die Seite alle Dateien (Java-Klassen, Klammern, fehlende Klassen und Texturen, unbekannte Befehle, JSON) und testet Shader in der 3D-Vorschau. Findet sie Fehler, repariert die KI sie selbst (bis zu 3 Runden).
- **Echte Fabric-Versionen:** Für Mods erzeugt die Seite build.gradle, settings.gradle und gradle.properties selbst, mit den aktuellen Versionen von fabricmc.net.
- **KI-Bauen:** Shaderpacks für Iris/OptiFine, Fabric-Mods als Gradle-Projekt (mit Pixel-Texturen) und Datapacks für Minecraft 1.16.5 bis 1.21.8. Die KI kennt die Unterschiede zwischen den Versionen (pack_format, Ordnernamen, Item-Komponenten, Registry-Code).
- **Automatische Prüfung:** kaputtes JSON, fehlende Dateien, falsche Ordnernamen, fehlende Shader-Partner und mehr.
- **3D-Vorschau:** Der echte Shader-Code läuft live auf einer kleinen Minecraft-Insel (gbuffers, deferred, composite, final), mit Uhrzeit, Regen, Fotos und 8-Sekunden-Video.
- **Mod-Vorschau:** Items und Blöcke im Inventar-Look.
- **Ändern und Fehler-Doktor:** Änderungswünsche oder Fehlermeldungen einfügen, die KI repariert das Projekt.

> Beim ersten Mal lädt die KI ihr Gehirn herunter (Klein ca. 1,5 GB, Mittel ca. 2,5 GB, Gross ca. 5,5 GB). Danach liegt es im Browser-Speicher und startet schnell.

## Direkt in Minecraft öffnen (Windows)

`Block-Schmiede Starter.bat` doppelklicken, nachdem die ZIP heruntergeladen wurde. Der Starter

1. nimmt die neueste Block-Schmiede-ZIP aus dem Download-Ordner,
2. findet Profile in der Modrinth App, in CurseForge und im normalen Launcher,
3. legt Shader in `shaderpacks` und schaltet sie in Iris direkt ein, oder legt Datapacks in eine Welt,
4. öffnet danach Minecraft.

Probelauf ohne Änderungen: `powershell -ExecutionPolicy Bypass -File starter.ps1 -Test`

## Dateien

- `index.html` – die Seite (Quelle)
- `docs/index.html` – die Seite für GitHub Pages, gebaut mit `build-github.ps1`
- `starter.ps1`, `Block-Schmiede Starter.bat` – der Starter für Windows
