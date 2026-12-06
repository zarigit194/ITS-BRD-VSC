PrimzahlSieb – GTP Praktikum Woche 4, 5 und 6

Konzept für ein Assemblerprogramm, das alle Primzahlen von 2 bis 1000 mit dem Sieb des Eratosthenes berechnet. Dieses Konzept wird in den folgenden Praktikumsterminen verfeinert.

1. Analyse der Aufgabenstellung

Ziel: Alle Primzahlen im Intervall 2 bis 1000 bestimmen und in einem eigenen Speicherbereich ablegen.

Was ist eine Primzahl? Eine natürliche Zahl größer als 1, die nur durch 1 und sich selbst teilbar ist.

Idee des Siebs:

Zu Beginn werden alle Zahlen von 2 bis 1000 als mögliche Primzahlen markiert.
Man beginnt bei der kleinsten Zahl, der 2. Sie ist eine Primzahl, also werden alle ihre Vielfachen gestrichen.
Die nächste nicht gestrichene Zahl ist wieder eine Primzahl (3). Auch ihre Vielfachen werden gestrichen.
Bereits gestrichene Zahlen (z. B. 4, 6, 9) werden übersprungen.
Am Ende sind alle nicht gestrichenen Zahlen Primzahlen.

Optimierungen (laut Aufgabenstellung):

Das Streichen der Vielfachen einer Primzahl p beginnt erst bei p * p, da alle kleineren Vielfachen (2p, 3p, ...) bereits durch kleinere Primzahlen gestrichen wurden.
Daraus folgt: Sobald p * p > 1000 ist, kann das Sieben beendet werden. Wegen 31 * 31 = 961 und 32 * 32 = 1024 reicht es, p bis 31 zu betrachten.

Aufteilung (Teile und herrsche):

Teilfunktion	Aufgabe
Initialisierung	Alle Feldelemente auf „Primzahl“ setzen (außer 0 und 1)
Sieb	Vielfache aller Primzahlen auf „keine Primzahl“ setzen
Abspeichern	Gesiebtes Feld durchlaufen, Primzahlen in zweites Feld schreiben

Erwartetes Ergebnis: 168 Primzahlen (2, 3, 5, 7, …, 997).

2. Aufbau des Programms
2.1 Pseudocode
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
2.2 Java-Programm
java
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
3. Verwendete Felder und Elementtypen
Feld	Anzahl Elemente	Elementtyp	Größe	Bedeutung
sieb	1001 (0 … 1000)	Byte	1001 Byte	Index = Zahl, Wert 1 = Primzahl, 0 = keine
primzahlen	168	Halbwort (2 Byte, unsigned)	336 Byte	Die gefundenen Primzahlen, aufsteigend

Begründung der Typen:

sieb: Jedes Element speichert nur einen Wahrheitswert (0 oder 1). Ein Byte ist die kleinste direkt adressierbare Einheit und damit speichereffizient.
primzahlen: Die größte Primzahl ist 997. Ein Byte reicht nur bis 255, daher wird ein Halbwort (bis 65535) verwendet.

Weitere Variable: anzahl zählt die gespeicherten Primzahlen und ist gleichzeitig der nächste freie Index im Feld primzahlen.

4. Speicheraufbau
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

Allgemeine Formel für die Adressberechnung:

Adresse(Element) = Startadresse des Feldes + Index * Elementgröße

Alignment: Da sieb eine ungerade Länge (1001 Byte) hat, würde ein direkt dahinter liegendes Feld auf einer ungeraden Adresse beginnen. Halbwörter sollten jedoch auf geraden Adressen liegen. Deshalb wird primzahlen ausgerichtet (Alignment auf 2 bzw. 4 Byte).

5. Woche 5: Kontrollstrukturen der Teilfunktion „Sieb“

In Woche 5 wurden Teil 1 (Initialisierung) und Teil 2 (Sieb) in Assembler umgesetzt und das Feld sieb angelegt. Teil 3 (Abspeichern) folgt später.

5.1 Datenstruktur
asm
MAX     EQU     1000
PRIM    EQU     1
GESTR   EQU     0
        AREA MyData, DATA, align = 2
sieb    SPACE   MAX + 1         ; 1001 Byte, Index = Zahl

Das Feld liegt im RAM (Datenbereich), weil es beschrieben wird. Zugriff auf sieb[i] mit Register-Offset-Adressierung: LDRB/STRB rX, [r0, r3] (r0 = Startadresse, r3 = Index), passend zur Formel Adresse(i) = sieb + i * 1.

5.2 Verfeinerung des Konzepts: Schrittweite

Nach Aufgabenstellung wird beim Streichen auch die Schrittweite optimiert: Für p = 2 ist sie p, für ungerade p ist sie 2 * p, weil die geraden Vielfachen schon durch 2 gestrichen sind (11·11, 13·11, 15·11, …).

p = 2
solange p * p <= MAX:
    wenn sieb[p] == 1:
        wenn p == 2: schritt = p   sonst: schritt = 2 * p
        für k = p * p bis MAX, Schritt schritt:
            sieb[k] = 0
    p = p + 1
5.3 Registerbelegung
Register	Inhalt
r0	Startadresse sieb
r1	MAX (1000)
r2	p
r3	Laufvariable i (Teil 1) bzw. k (Teil 2)
r4	p * p
r5	Schrittweite (p bzw. 2 * p)
r6	zu schreibender Wert (PRIM / GESTR)
r7	gelesenes sieb[p]
5.4 Schema der Kontrollstrukturen

Umsetzung nach dem Schema aus der Vorlesung. Da - in Labels nicht erlaubt ist, wird _ verwendet; nn ist eine laufende Nummer, damit jedes Label eindeutig ist (z. B. do_02 und do_05).

if-then-else

if_nn       Auswertung der Bedingung (CMP)
            Bbed      then_nn
            B         else_nn          ; ohne else-Zweig: B endif_nn
then_nn     Anweisungsfolge 1
            B         endif_nn
else_nn     Anweisungsfolge 2
endif_nn

while

while_nn    Auswertung der Bedingung (CMP)
            Blaufbed  do_nn
            B         endwhile_nn
do_nn       Anweisungsfolge
            B         while_nn
endwhile_nn

for

for_nn      Laufvariable auf Startwert setzen
until_nn    Laufvariable auf Endwert testen (CMP)
            Blfv>=Endwert  enddo_nn
do_nn       Anweisungsfolge
step_nn     Laufvariable um Schrittwert erhöhen
            B         until_nn
enddo_nn
5.5 Sprunglabel der Code-Blöcke
Nr.	Struktur	Labels	Bedingung / Sprung
01	for (Teil 1.2, Init)	for_01, until_01, do_01, step_01, enddo_01	CMP r3, r1 / BHI enddo_01: Ende bei i > MAX
02	while (Teil 2.1, äußere Schleife)	while_02, do_02, endwhile_02	CMP r4, r1 / BLS do_02: weiter bei p * p <= MAX, sonst B endwhile_02
03	if ohne else (Teil 2.2, ist p prim?)	if_03, then_03, endif_03	CMP r7, #PRIM / BEQ then_03, sonst B endif_03
04	if-then-else (Schrittweite)	if_04, then_04, else_04, endif_04	CMP r2, #2 / BEQ then_04 (schritt = p), sonst B else_04 (schritt = 2 * p)
05	for (Teil 2.3/2.4, Vielfache streichen)	for_05, until_05, do_05, step_05, enddo_05	Start k = p * p; CMP r3, r1 / BHI enddo_05: Ende bei k > MAX; Schritt k = k + schritt
–	Programmende	forever	Endlosschleife aus der Vorlage

Verschachtelung: while_02 enthält if_03; im then-Zweig von if_03 liegen if_04 und for_05.

5.6 Vergleichs- und Sprungbefehle

CMP Rn, Op berechnet Rn − Op, verwirft das Ergebnis und setzt nur die Flags (N, Z, C, V). Der folgende bedingte Sprung wertet die Flags aus.

Befehl	Typ	Sprung, wenn	Einsatz
BHI (higher)	unsigned	Rn > N	Abbruch der for-Schleifen 01 und 05
BLS (lower or same)	unsigned	Rn <= N	Laufbedingung der while-Schleife 02
BEQ (equal)	–	Rn = N	if_03 (sieb[p] = PRIM), if_04 (p = 2)
B	unbedingt	immer	Sprung zu else/endif/endwhile, Rücksprung zu until_nn bzw. while_nn

Warum unsigned? Merkregel: higher, lower, carry sind unsigned-Vergleiche, greater, less sind signed-Vergleiche. Indizes und Zahlen 0 … 1000 sind nie negativ, daher sind BHI/BLS semantisch richtig (BGT/BLE würden hier zufällig dasselbe liefern).

Warum BHI im for-Schema („lfv >= Endwert“)? MAX = 1000 gehört noch zum Intervall, der Endwert ist also MAX + 1. i >= MAX + 1 ist dasselbe wie i > MAX, daher BHI mit r1 = MAX.

5.7 Test im Debugger
Breakpoint auf forever setzen, Programm laufen lassen.
Im Memory-Fenster die Adresse von sieb öffnen.
Erwartung: Bytes an Offset 2, 3, 5, 7, 11, … = 01; an 0, 1, 4, 6, 8, 9, … = 00. Insgesamt 168 Einsen, letzte bei Offset 997 (0x3E5).
6. Woche 6: Teilfunktion „Abspeichern“

In Woche 6 wurde Teil 3 (Abspeichern) in Assembler umgesetzt. Das gesiebte Feld sieb wird von 2 bis MAX durchlaufen; jede Zahl i mit sieb[i] = 1 wird als Halbwort in das Feld primzahlen geschrieben.

6.1 Datenstruktur
asm
ANZ_PRIM   EQU     168
           ALIGN   2                 ; gerade Adresse für Halbwörter
primzahlen SPACE   ANZ_PRIM * 2      ; 168 Halbwörter = 336 Byte
           ALIGN   4
anzahl     SPACE   4                 ; Anzahl gefundener Primzahlen (1 Wort)

ALIGN 2 ist nötig, weil sieb 1001 Byte (ungerade) lang ist. Ohne Ausrichtung könnte primzahlen auf einer ungeraden Adresse beginnen. Die Variable anzahl wird am Ende in den Speicher geschrieben, damit sie im Debugger sichtbar ist.

6.2 Registerbelegung (Teil 3)
Register	Inhalt
r0	Startadresse sieb
r1	MAX (1000)
r3	Laufvariable i
r7	gelesenes sieb[i]
r8	Startadresse primzahlen
r9	anzahl (= nächster freier Index in primzahlen)
r10	Adresse der Variable anzahl

6.3 Sprunglabel der Code-Blöcke (Fortsetzung von 5.5)
Nr.	Struktur	Labels	Bedingung / Sprung
06	for (Teil 3.2, Feld durchlaufen)	for_06, until_06, do_06, step_06, enddo_06	Start i = 2; CMP r3, r1 / BHI enddo_06: Ende bei i > MAX
07	if ohne else (Teil 3.3, ist i prim?)	if_07, then_07, endif_07	CMP r7, #PRIM / BEQ then_07, sonst B endif_07

Verschachtelung: for_06 enthält if_07.

6.4 Adressierung beim Abspeichern
asm
STRH    r3, [r8, r9, LSL #1]     ; primzahlen[anzahl] = i

STRH speichert die unteren 16 Bit (Halbwort). Die Adresse wird mit Register-Offset und Verschiebung berechnet: r8 + (r9 << 1) = primzahlen + anzahl * 2. Das entspricht der Formel Adresse(j) = primzahlen + j * 2 aus Abschnitt 4.

6.5 Test im Debugger
Breakpoint auf forever setzen, Programm laufen lassen.
Im Watch-Fenster den Ausdruck *((uint16_t *)&primzahlen)@168 eintragen (Halbwörter, da 2 Byte pro Primzahl).
Erwartung: primzahlen[0] = 2, [1] = 3, [2] = 5, …, [167] = 997.
Variable anzahl im Watch-Fenster: Erwartung 168.
7. Nicht gelöste Aufgaben

Alle Teilaufgaben bis einschließlich Woche 6 wurden bearbeitet.