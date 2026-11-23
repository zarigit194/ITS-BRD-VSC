# PrimzahlSieb – GTP Praktikum Woche 4

Konzept für ein Assemblerprogramm, das alle Primzahlen von 2 bis 1000 mit dem
**Sieb des Eratosthenes** berechnet. Dieses Konzept wird in den folgenden
Praktikumsterminen verfeinert.

---

## 1. Analyse der Aufgabenstellung

**Ziel:** Alle Primzahlen im Intervall 2 bis 1000 bestimmen und in einem
eigenen Speicherbereich ablegen.

**Was ist eine Primzahl?** Eine natürliche Zahl größer als 1, die nur durch 1
und sich selbst teilbar ist.

**Idee des Siebs:**
1. Zu Beginn werden alle Zahlen von 2 bis 1000 als mögliche Primzahlen markiert.
2. Man beginnt bei der kleinsten Zahl, der 2. Sie ist eine Primzahl, also werden
   alle ihre Vielfachen gestrichen.
3. Die nächste nicht gestrichene Zahl ist wieder eine Primzahl (3). Auch ihre
   Vielfachen werden gestrichen.
4. Bereits gestrichene Zahlen (z. B. 4, 6, 9) werden übersprungen.
5. Am Ende sind alle nicht gestrichenen Zahlen Primzahlen.

**Optimierungen (laut Aufgabenstellung):**
- Das Streichen der Vielfachen einer Primzahl `p` beginnt erst bei `p * p`,
  da alle kleineren Vielfachen (`2p, 3p, ...`) bereits durch kleinere
  Primzahlen gestrichen wurden.
- Daraus folgt: Sobald `p * p > 1000` ist, kann das Sieben beendet werden.
  Wegen `31 * 31 = 961` und `32 * 32 = 1024` reicht es, `p` bis 31 zu
  betrachten.

**Aufteilung (Teile und herrsche):**

| Teilfunktion       | Aufgabe                                                     |
|--------------------|-------------------------------------------------------------|
| Initialisierung    | Alle Feldelemente auf „Primzahl“ setzen (außer 0 und 1)     |
| Sieb               | Vielfache aller Primzahlen auf „keine Primzahl“ setzen      |
| Abspeichern        | Gesiebtes Feld durchlaufen, Primzahlen in zweites Feld schreiben |

**Erwartetes Ergebnis:** 168 Primzahlen (2, 3, 5, 7, …, 997).

---

## 2. Aufbau des Programms

### 2.1 Pseudocode

```
MAX = 1000

// Teil 1: Initialisierung
sieb[0] = 0
sieb[1] = 0
für i = 2 bis MAX:
    sieb[i] = 1

// Teil 2: Sieb
p = 2
solange p * p <= MAX:
    wenn sieb[p] == 1:
        k = p * p
        solange k <= MAX:
            sieb[k] = 0
            k = k + p
    p = p + 1

// Teil 3: Abspeichern
anzahl = 0
für i = 2 bis MAX:
    wenn sieb[i] == 1:
        primzahlen[anzahl] = i
        anzahl = anzahl + 1
```

### 2.2 Java-Programm

```java
public class PrimzahlSieb {
    static final int MAX = 1000;
    static final int ANZ_PRIM = 168;

    public static void main(String[] args) {
        byte[]  sieb       = new byte[MAX + 1];
        short[] primzahlen = new short[ANZ_PRIM];
        int anzahl = 0;

        // Teil 1: Initialisierung
        sieb[0] = 0;
        sieb[1] = 0;
        for (int i = 2; i <= MAX; i++) {
            sieb[i] = 1;
        }

        // Teil 2: Sieb
        for (int p = 2; p * p <= MAX; p++) {
            if (sieb[p] == 1) {
                for (int k = p * p; k <= MAX; k += p) {
                    sieb[k] = 0;
                }
            }
        }

        // Teil 3: Abspeichern
        for (int i = 2; i <= MAX; i++) {
            if (sieb[i] == 1) {
                primzahlen[anzahl] = (short) i;
                anzahl++;
            }
        }
    }
}
```

---

## 3. Verwendete Felder und Elementtypen

| Feld         | Anzahl Elemente | Elementtyp                 | Größe      | Bedeutung                              |
|--------------|-----------------|----------------------------|------------|----------------------------------------|
| `sieb`       | 1001 (0 … 1000) | Byte                       | 1001 Byte  | Index = Zahl, Wert 1 = Primzahl, 0 = keine |
| `primzahlen` | 168             | Halbwort (2 Byte, unsigned)| 336 Byte   | Die gefundenen Primzahlen, aufsteigend |

**Begründung der Typen:**
- `sieb`: Jedes Element speichert nur einen Wahrheitswert (0 oder 1). Ein Byte
  ist die kleinste direkt adressierbare Einheit und damit speichereffizient.
- `primzahlen`: Die größte Primzahl ist 997. Ein Byte reicht nur bis 255,
  daher wird ein Halbwort (bis 65535) verwendet.

**Weitere Variable:** `anzahl` zählt die gespeicherten Primzahlen und ist
gleichzeitig der nächste freie Index im Feld `primzahlen`.

---

## 4. Speicheraufbau

```
Feld "sieb": 1001 Elemente, Typ Byte (0 = keine Primzahl, 1 = Primzahl)
Index = Zahl  →  Adresse(i) = sieb + i * 1

  Index:   [0] [1] [2] [3] [4] [5] [6] [7] ... [1000]
  Wert:     0   0   1   1   0   1   0   1  ...    0

(Lücke für Alignment auf gerade Adresse)

Feld "primzahlen": 168 Elemente, Typ Halbwort (2 Byte, unsigned)
Adresse(j) = primzahlen + j * 2

  Index:   [0]  [1]  [2]  [3]  ...  [167]
  Wert:     2    3    5    7   ...   997

Gesamtgröße: 1001 Byte + 336 Byte (+ Alignment)
```

**Allgemeine Formel für die Adressberechnung:**

```
Adresse(Element) = Startadresse des Feldes + Index * Elementgröße
```

**Alignment:** Da `sieb` eine ungerade Länge (1001 Byte) hat, würde ein direkt
dahinter liegendes Feld auf einer ungeraden Adresse beginnen. Halbwörter sollten
jedoch auf geraden Adressen liegen. Deshalb wird `primzahlen` ausgerichtet
(Alignment auf 2 bzw. 4 Byte).

---

## 5. Nicht gelöste Aufgaben

<!-- Hier eintragen, welche Teile nicht gelöst werden konnten, mit Begründung. -->
<!-- Beispiel: "Teil X: noch nicht umgesetzt, weil ..." -->
