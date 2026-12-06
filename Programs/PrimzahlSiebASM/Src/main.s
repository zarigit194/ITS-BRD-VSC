;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Silke Behn (Vorlage), Zahra (Entwurf)
;* Version            : V3.0
;* Date               : 06.12.2026
;* Description        : GTP Praktikum Woche 4/5/6 - PrimzahlSieb
;*                    : Berechnung aller Primzahlen von 2 bis 1000 mit dem
;*                    : Sieb des Eratosthenes.
;*                    :
;*                    : Woche 4: Entwurf als Kommentare.
;*                    : Woche 5: Assembler-Code fuer die Kontrollstrukturen
;*                    : der Teilfunktion "Sieb" (Teil 1 und 2) ergaenzt,
;*                    : Datenstruktur "sieb" angelegt.
;*                    : Woche 6: Teilfunktion "Abspeichern" (Teil 3)
;*                    : umgesetzt, Felder "primzahlen" und "anzahl" angelegt.
;*******************************************************************************
    EXTERN initITSboard
    EXTERN lcdPrintS            ;Display ausgabe
    EXTERN GUI_init
;	EXTERN TP_Init

;********************************************
; Konstanten
;********************************************
MAX         EQU     1000    ; Obergrenze des Intervalls
ANZ_PRIM    EQU     168     ; Anzahl der Primzahlen zwischen 2 und 1000
                            ; (Groesse des Ergebnisfeldes, fuer Teil 3)
PRIM        EQU     1       ; Wert im Sieb: Zahl ist (noch) eine Primzahl
GESTR       EQU     0       ; Wert im Sieb: Zahl ist gestrichen (keine Primzahl)

;********************************************
; Data section, aligned on 4-byte boundery
;********************************************

	AREA MyData, DATA, align = 2

	    GLOBAL text
DEFAULT_BRIGHTNESS DCW  800

text	DCB	"Hallo liebes TI-Labor (asm-project)",0

; --- Feld "sieb" (Woche 5) ---
; MAX + 1 = 1001 Bytes, Index = Zahl, Wert PRIM (1) oder GESTR (0)
; Adresse von sieb[i] = Startadresse(sieb) + i * 1
        GLOBAL sieb
sieb	SPACE	MAX + 1

; --- Feld "primzahlen" (Woche 6) ---
; ANZ_PRIM = 168 Halbwoerter (2 Byte), Adresse von primzahlen[j]
; = Startadresse(primzahlen) + j * 2
; ALIGN 2: sieb ist 1001 Byte lang (ungerade), daher wird hier auf
; eine gerade Adresse aufgefuellt, damit die Halbwoerter korrekt liegen.
        ALIGN   2
        GLOBAL  primzahlen
primzahlen SPACE ANZ_PRIM * 2

; --- Variable "anzahl" (Woche 6) ---
; Anzahl der gefundenen Primzahlen (Erwartung: 168), 1 Wort
        ALIGN   4
        GLOBAL  anzahl
anzahl  SPACE   4

; --- Felder und Variablen ---
;
; Feld "sieb" (angelegt, s.o.):
;   - MAX + 1 = 1001 Elemente, jedes Element ist 1 Byte gross
;   - Der Index ist die Zahl selbst: sieb[i] gehoert zur Zahl i
;   - Inhalt: 1 = Primzahl, 0 = keine Primzahl
;   - Adresse von sieb[i] = Startadresse(sieb) + i * 1
;
; Feld "primzahlen" (angelegt in Woche 6, s.o.):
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
;         byte[]  sieb       = new byte[MAX + 1]; 
;         short[] primzahlen = new short[168];     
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
;
; Registerbelegung fuer Teil 1 und 2:
;   r0 = Startadresse sieb     r4 = p * p
;   r1 = MAX                   r5 = Schrittweite (p bzw. 2*p)
;   r2 = p                     r6 = zu schreibender Wert (PRIM / GESTR)
;   r3 = i bzw. k              r7 = gelesenes sieb[p]
;
; Kontrollstrukturen nach dem Schema der Vorlesung
; ("-" ist in Labels nicht erlaubt, daher "_"):
;   if_nn / then_nn / else_nn / endif_nn
;   while_nn / do_nn / endwhile_nn
;   for_nn / until_nn / do_nn / step_nn / enddo_nn
; Alle Werte sind >= 0 -> unsigned-Spruenge (BHI: >, BLS: <=)

        LDR     r0, =sieb           ; r0 = Startadresse von sieb
        LDR     r1, =MAX            ; r1 = Obergrenze

; 1.1  sieb[0] = 0 und sieb[1] = 0
        MOVS    r6, #GESTR     ; r6 = 0
        STRB    r6, [r0, #0]
        STRB    r6, [r0, #1]

; 1.2  for (i = 2; i <= MAX; i++) sieb[i] = PRIM
        MOVS    r6, #PRIM
for_01
        MOVS    r3, #2              ; Laufvariable auf Startwert setzen: i = 2
until_01
        CMP     r3, r1              ; Laufvariable auf Endwert testen
        BHI     enddo_01            ; i > MAX (= i >= MAX+1) -> Schleife beenden
do_01
        STRB    r6, [r0, r3]        ; sieb[i] = PRIM
step_01
        ADDS    r3, r3, #1          ; i = i + 1
        B       until_01
enddo_01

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
;          Schrittweite (Woche 5): fuer p = 2 ist sie p, fuer ungerade p
;          ist sie 2*p, da die geraden Vielfachen schon durch 2
;          gestrichen sind (z.B. 11*11, 13*11, 15*11, ...)
;
; 2.4          sieb[k] = 0 setzen (Vielfaches streichen)
;              k um die Schrittweite erhoehen (naechstes Vielfaches)
;              zurueck zum Anfang der inneren Schleife (2.3)
;
; 2.5      p um 1 erhoehen
;          zurueck zum Anfang der aeusseren Schleife (2.1)
;
; Pseudocode:
;   p = 2
;   solange p * p <= MAX:
;       wenn sieb[p] == 1:
;           wenn p == 2: schritt = p   sonst: schritt = 2 * p
;           k = p * p
;           solange k <= MAX:
;               sieb[k] = 0
;               k = k + schritt
;       p = p + 1

        MOVS    r2, #2              ; p = 2

; 2.1  while (p * p <= MAX)
while_02
        MUL     r4, r2, r2          ; Auswertung der Bedingung: r4 = p * p
        CMP     r4, r1
        BLS     do_02               ; p * p <= MAX -> Schleifenrumpf
        B       endwhile_02         ; p * p > MAX  -> Sieben beendet
do_02

; 2.2  if (sieb[p] == PRIM)
if_03
        LDRB    r7, [r0, r2]        ; Auswertung der Bedingung: r7 = sieb[p]
        CMP     r7, #PRIM
        BEQ     then_03             ; sieb[p] == 1 -> p ist Primzahl
     B       endif_03            ; kein else: p gestrichen -> weiter 2.5
then_03

;      Schrittweite: if (p == 2) schritt = p; else schritt = 2 * p;
if_04
        CMP     r2, #2              ; Auswertung der Bedingung
        BEQ     then_04             ; p == 2
        B       else_04             ; p != 2 (ungerade Primzahl)
then_04
        MOV     r5, r2              ; Anweisungsfolge 1: schritt = p
        B       endif_04
else_04
        LSLS    r5, r2, #1          ; Anweisungsfolge 2: schritt = 2 * p
endif_04

; 2.3/2.4  for (k = p * p; k <= MAX; k = k + schritt) sieb[k] = GESTR
        MOVS    r6, #GESTR
for_05
        MOV     r3, r4              ; Startwert setzen: k = p * p
until_05
        CMP     r3, r1              ; Laufvariable auf Endwert testen
        BHI     enddo_05            ; k > MAX -> Obergrenze ueberschritten
do_05
        STRB    r6, [r0, r3]        ; sieb[k] = GESTR (Vielfaches streichen)
step_05
        ADD     r3, r3, r5          ; k = k + schritt
        B       until_05
enddo_05

endif_03
; 2.5  p = p + 1, zurueck zu 2.1
        ADDS    r2, r2, #1
        B       while_02
endwhile_02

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
;
; Registerbelegung fuer Teil 3:
;   r0 = Startadresse sieb         r7 = gelesenes sieb[i]
;   r1 = MAX                       r8 = Startadresse primzahlen
;   r3 = Laufvariable i            r9 = anzahl (= naechster freier Index)
;   r10 = Adresse der Variable anzahl

        LDR     r0, =sieb           ; r0 = Startadresse von sieb
        LDR     r1, =MAX            ; r1 = Obergrenze
        LDR     r8, =primzahlen     ; r8 = Startadresse von primzahlen

; 3.1  anzahl = 0
        MOV     r9, #0

; 3.2  for (i = 2; i <= MAX; i++)
for_06
        MOVS    r3, #2              ; Laufvariable auf Startwert setzen: i = 2
until_06
        CMP     r3, r1              ; Laufvariable auf Endwert testen
        BHI     enddo_06            ; i > MAX -> Schleife beenden
do_06

; 3.3  if (sieb[i] == PRIM)
if_07
        LDRB    r7, [r0, r3]        ; Auswertung der Bedingung: r7 = sieb[i]
        CMP     r7, #PRIM
        BEQ     then_07             ; sieb[i] == 1 -> i ist Primzahl
        B       endif_07            ; kein else: i gestrichen -> nichts tun
then_07
        STRH    r3, [r8, r9, LSL #1] ; primzahlen[anzahl] = i
                                     ; Adresse = primzahlen + anzahl * 2
        ADD     r9, r9, #1          ; anzahl = anzahl + 1
endif_07

; 3.4  i = i + 1, zurueck zu 3.2
step_06
        ADDS    r3, r3, #1          ; i = i + 1
        B       until_06
enddo_06

; Ergebnis: anzahl im Speicher ablegen (fuer den Debugger)
        LDR     r10, =anzahl
        STR     r9, [r10]           ; anzahl = r9 (Erwartung: 168)

; === Teil 4: Programmende ============================================
; Endlosschleife (aus der Vorlage), damit der Prozessor nicht in
; undefinierten Speicher weiterlaeuft. Das Ergebnis kann im Debugger
; im Debugger angesehen werden: Breakpoint auf forever setzen,
; im Watch-Fenster:  *((uint16_t *)&primzahlen)@168
; Erwartung: primzahlen[0] = 2, ..., primzahlen[167] = 997,
; anzahl = 168.
;
; Pseudocode:
;   wiederhole fuer immer:
;       nichts tun

forever	b	forever		; nowhere to retun if main ends
		ENDP

		ALIGN

		END
