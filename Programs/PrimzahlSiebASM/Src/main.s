;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Silke Behn (Vorlage), Zahra (Entwurf)
;* Version            : V1.0
;* Date               : 23.11.2026
;* Description        : GTP Praktikum Woche 4 - PrimzahlSieb
;*                    : Berechnung aller Primzahlen von 2 bis 1000 mit dem
;*                    : Sieb des Eratosthenes.
;*                    :
;*                    : Hinweis: Diese Datei enthaelt bisher NUR Kommentare
;*                    : (Entwurf). Der Assembler-Code fuer das Sieb wird in
;*                    : den naechsten Terminen ergaenzt. Der vorhandene Code
;*                    : stammt aus der Projektvorlage.
;*******************************************************************************
    EXTERN initITSboard
    EXTERN lcdPrintS            ;Display ausgabe
    EXTERN GUI_init
;	EXTERN TP_Init

;********************************************
; Konstanten (geplant)
;********************************************
; MAX       = 1000   Obergrenze des Intervalls
; ANZ_PRIM  = 168    Anzahl der Primzahlen zwischen 2 und 1000
;                    (Groesse des Ergebnisfeldes)
; PRIM      = 1      Wert im Sieb: Zahl ist (noch) eine Primzahl
; GESTR     = 0      Wert im Sieb: Zahl ist gestrichen (keine Primzahl)

;********************************************
; Data section, aligned on 4-byte boundery
;********************************************

	AREA MyData, DATA, align = 2

	    GLOBAL text
DEFAULT_BRIGHTNESS DCW  800

text	DCB	"Hallo liebes TI-Labor (asm-project)",0

; --- Geplante Felder und Variablen ---
;
; Feld "sieb":
;   - MAX + 1 = 1001 Elemente, jedes Element ist 1 Byte gross
;   - Der Index ist die Zahl selbst: sieb[i] gehoert zur Zahl i
;   - Inhalt: 1 = Primzahl, 0 = keine Primzahl
;   - Adresse von sieb[i] = Startadresse(sieb) + i * 1
;
; Feld "primzahlen":
;   - ANZ_PRIM = 168 Elemente, jedes Element ist 2 Byte gross
;     (Halbwort, vorzeichenlos), da Werte bis 997 nicht in ein
;     Byte (max. 255) passen
;   - Inhalt: die gefundenen Primzahlen in aufsteigender Reihenfolge
;   - Adresse von primzahlen[j] = Startadresse(primzahlen) + j * 2
;   - Das Feld muss auf einer geraden Adresse beginnen (Alignment),
;     da "sieb" eine ungerade Laenge (1001 Byte) hat
;
; Variable "anzahl":
;   - Zaehlt, wie viele Primzahlen bereits abgespeichert wurden
;   - Gibt gleichzeitig den naechsten freien Index in "primzahlen" an

;********************************************
; Entwurf in Java
;********************************************
; public class PrimzahlSieb {
;     static final int MAX = 1000;
;
;     public static void main(String[] args) {
;         byte[]  sieb       = new byte[MAX + 1]; // 1001 جعبه‌ی ۱ بایتی
;         short[] primzahlen = new short[168];    // جعبه‌های ۲ بایتی برای جواب
;         int anzahl = 0;
;
;         // 1. Initialisieren
;         sieb[0] = 0;
;         sieb[1] = 0;
;         for (int i = 2; i <= MAX; i++) {
;             sieb[i] = 1;
;         }
;
;         // 2. Sieben
;         for (int p = 2; p * p <= MAX; p++) {
;             if (sieb[p] == 1) {
;                 for (int k = p * p; k <= MAX; k += p) {
;                     sieb[k] = 0;
;                 }
;             }
;         }
;
;         // 3. Abspeichern
;         for (int i = 2; i <= MAX; i++) {
;             if (sieb[i] == 1) {
;                 primzahlen[anzahl] = (short) i;
;                 anzahl++;
;             }
;         }
;     }
; }

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************

	AREA |.text|, CODE, READONLY, ALIGN = 3

;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]

main	PROC
        BL initITSboard
		ldr r1, =DEFAULT_BRIGHTNESS
		ldrh r0, [r1]
		bl GUI_init
		mov r0, #0x00
;		bl TP_Init

		LDR	r0,=text
        BL  lcdPrintS

; === Teil 1: Initialisierung des Siebs ===============================
; Ziel: Zunaechst werden alle Zahlen als moegliche Primzahlen markiert.
;
; 1.1  sieb[0] = 0 und sieb[1] = 0 setzen
;      (0 und 1 sind per Definition keine Primzahlen)
; 1.2  Schleife: fuer i = 2 bis MAX
;          sieb[i] = 1 setzen
;          i um 1 erhoehen
;
; Pseudocode:
;   sieb[0] = 0
;   sieb[1] = 0
;   fuer i = 2 bis MAX:
;       sieb[i] = 1

; === Teil 2: Sieb (Vielfache streichen) ==============================
; Ziel: Alle Vielfachen von Primzahlen werden auf 0 gesetzt.
;
; 2.1  Aeussere Schleife: p beginnt bei 2
;      Abbruchbedingung: p * p > MAX
;      (ab hier sind alle Nicht-Primzahlen bereits gestrichen)
;
; 2.2      Pruefen: ist sieb[p] == 1 ?
;          - Nein: p wurde bereits gestrichen, keine Primzahl
;                  -> direkt weiter mit 2.5
;          - Ja:   p ist eine Primzahl -> weiter mit 2.3
;
; 2.3      Innere Schleife: k beginnt bei p * p
;          (kleinere Vielfache wurden bereits durch kleinere
;          Primzahlen gestrichen)
;          Abbruchbedingung: k > MAX
;
; 2.4          sieb[k] = 0 setzen (Vielfaches streichen)
;              k um p erhoehen (naechstes Vielfaches)
;              zurueck zum Anfang der inneren Schleife (2.3)
;
; 2.5      p um 1 erhoehen
;          zurueck zum Anfang der aeusseren Schleife (2.1)
;
; Pseudocode:
;   p = 2
;   solange p * p <= MAX:
;       wenn sieb[p] == 1:
;           k = p * p
;           solange k <= MAX:
;               sieb[k] = 0
;               k = k + p
;       p = p + 1

; === Teil 3: Abspeichern der Primzahlen ==============================
; Ziel: Das gesiebte Feld wird durchlaufen und jede Primzahl wird in
;       das Feld "primzahlen" geschrieben.
;
; 3.1  anzahl = 0 setzen
; 3.2  Schleife: fuer i = 2 bis MAX
; 3.3      Pruefen: ist sieb[i] == 1 ?
;          - Ja:   primzahlen[anzahl] = i   (als Halbwort speichern)
;                  anzahl um 1 erhoehen
;          - Nein: nichts tun
; 3.4      i um 1 erhoehen
;          zurueck zum Anfang der Schleife (3.2)
;
; Pseudocode:
;   anzahl = 0
;   fuer i = 2 bis MAX:
;       wenn sieb[i] == 1:
;           primzahlen[anzahl] = i
;           anzahl = anzahl + 1

; === Teil 4: Programmende ============================================
; Endlosschleife (aus der Vorlage), damit der Prozessor nicht in
; undefinierten Speicher weiterlaeuft. Das Ergebnis kann im Debugger
; im Feld "primzahlen" angesehen werden (anzahl sollte 168 sein).
;
; Pseudocode:
;   wiederhole fuer immer:
;       nichts tun

forever	b	forever		; nowhere to retun if main ends
		ENDP

		ALIGN

		END
