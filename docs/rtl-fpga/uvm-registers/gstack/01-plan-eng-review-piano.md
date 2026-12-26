# gstack plan-eng-review sul PIANO.md (versione 1), 25/12/2026

Skill seguita a mano: niente preambolo, telemetria, domande o rete. Dove la skill chiede, ho preso la raccomandazione: **deciso da Claude, da rivedere**.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** piano, incarico, `guscio_comune.cpp`, `nomi.cpp`, `motore.cpp`, `cone.py`, `anticipa.py`, la parte di `genera.py` che scrive il guscio, i casi G3, il C di UVM. Una prova eseguita (rilievo 1).
- **NON verificato:** tutto quello che chiede Verilator, che non era ancora compilato: quando il chip ricalcola la logica dopo una scrittura VPI, UVM 2017 con funzioni nostre, la finestra fra fronte e `<=`.

## Ambito
**Va bene, non si riduce.** Riusa `nomi.cpp` (scrive già padrone e copie) e non tocca il motore.

## Rilievi

### 1. ALTO, architettura: la prova a caso non basta per dire che un registro si può scrivere
- **Piano, riga 13:** un registro si blocca solo se la prova a caso "dà un valore diverso", e cita proprio la "lettura anticipata fra FPGA".
- **Causa:** `anticipa.py:3-4`: la lettura "diventa un registro interno `D`". Se si scrive da fuori il registro dell'indirizzo, `D` resta vecchio per un ciclo.
- **Prova eseguita** con `anticipa.py` e `interprete.py` veri: `ptr` è l'indirizzo di una memoria che si riempie solo con una chiave a 32 bit.

| Ingressi | Scritture di `ptr` | Cicli diversi su 8.000 |
| --- | --- | --- |
| a caso, seme 0 / 1 / 2 | 821 / 808 / 809 | 0 / 0 / 0 |
| con la chiave nei primi 200 cicli | 814 | **768** (il primo: giusto 232, dato 0) |

- La prova accetta `ptr`, poi il banco vero legge valori sbagliati senza messaggio. È un limite già visto: `programma.py:33-34`, "dietro un indirizzo fisso a 32 bit il confronto a ingressi a caso non arriva mai".
- **Correzione:** i registri da cui dipende l'indirizzo di una lettura anticipata si trovano dalla struttura (le letture scelte e il loro cono) e si bloccano sempre, oppure si ricalcola `D`. La prova a caso resta come secondo controllo. Questo caso diventa un guasto da vedere.

### 2. ALTO, codice: manca il controllo su `UVM_HDL_MAX_WIDTH`
- **Fatto:** UVM passa un vettore di `UVM_HDL_MAX_WIDTH` bit, 1024 se non si cambia (`uvm_hdl.svh:52,68`), senza dire al C quanto è lungo. Il C di UVM si ferma se il registro è più largo (`uvm_hdl_verilator.c:121-129` e `188-195`).
- **Piano, riga 15:** l'elenco dei messaggi non ha questo caso. Il motore accetta valori fino a 4096 parole da 16 bit (`motore.cpp`, "larghezza di un nome").
- **Effetto:** leggere un registro di 2048 bit scrive 64 parole in un vettore da 32, cioè fuori dalla memoria del banco. UVM legge il limite con VPI; con solo `svdpi.h` deve arrivare in un altro modo.
- **Correzione:** passare al C il valore di `uvm_pkg::UVM_HDL_MAX_WIDTH` vero, fermarsi sopra, e provare 1024, 1025 e 2048 bit.

### 3. ALTO, prove: un solo banco con due costruzioni non può coprire tutti i casi G3
- **Piano, riga 21:** "Un solo banco UVM con dentro i chip di G3 [...] due costruzioni". La prova 5 dell'incarico chiede una prova per ogni caso.
- **Opzioni diverse:** su 53 righe di `cases/g3/cases.txt`, 15 ne hanno una che vale per tutta la costruzione: 11 `--public-flat-rw`, 1 `WALL`, 1 `-fno-dfg`, 1 `--no-timing`, 1 `--no-assert`. In due costruzioni non si distinguono. In più `g3_no_edge` e `g3_wall` hanno un `main.cpp` loro al posto del banco.
- **Nomi doppi:** `g3_mix` e `g3_mix_two_fpga` hanno lo stesso modulo `mix`, uno con 1 FPGA e uno con `--F 2`. Anche `k` è in due chip diversi (`constant_read/k.v`, `no_clock_change/k.v`). `genera.py:1987`: Verilator "keeps the first one it reads (MODDUP is only a warning, MISURATO)".
- **Effetto:** il test "due FPGA" passerebbe usando il guscio a una FPGA.
- **Correzione:** un gruppo per ogni insieme di opzioni; mai due moduli con lo stesso nome insieme; `MODDUP` come errore; una tabella caso -> test -> costruzione controllata da uno script.

### 4. MEDIO, prove: mancano casi di errore chiesti dall'incarico
- **Piano, riga 23:** "uno per ogni messaggio del punto 1.5, più il registro tolto e quello copiato".
- **Restano fuori:** `force` e `release` (punto 1.1), la scrittura nella finestra (1.4) e la scrittura su un registro non sicuro (1.3; c'è solo il guasto). La prova 2 dell'incarico chiede "scrittura a metà ciclo, `force` e `release`: per ognuno il valore giusto o un messaggio".
- **Correzione:** un caso per ogni messaggio dei punti 1.1-1.5.

### 5. MEDIO, ordine: la prova con le due versioni di UVM non è un passo del piano
- **Incarico, riga 47:** "Primo passo, tutte e due" (UVM 2017 e 2020.3.2).
- **Piano:** UVM 2017 è solo fra le cose non verificate (riga 8); nel paragrafo 3 non c'è nessuna prova che nomini una versione. Se 2017 non va, si scopre dopo aver scritto il codice.
- **Correzione:** passo 0: `backdoor.sh` con tutte e due. Nello stesso passo si misura come Verilator ricalcola dopo una scrittura VPI, perché il punto 1.4 si basa su quello.

### 6. BASSO, testo: `full_case` non è più una causa
- **Piano, riga 13** lo dà come motivo di valori diversi. `programma.py:30-32`: il convertitore riceve una copia "senza quei due nomi".
- **Correzione:** toglierlo dall'esempio, o dire in quale caso conta ancora.

## Sezioni
| Sezione | Esito |
| --- | --- |
| Ambito | va bene |
| Architettura | rilievo 1 |
| Codice | rilievi 2 e 6 |
| Prove | rilievi 3, 4 e 5 |
| Velocità | nessun rilievo provato: la copia dello stato c'è solo se il lato UVM è collegato |

**Controllato e scartato:** un registro con il padrone su un posto di arrivo dello scambio si rileggerebbe vecchio (`nomi.cpp`), ma con questo compilatore non succede (`g1-g2/RISULTATI.md:52-56`).

## Conto
CRITICO 0, ALTO 3, MEDIO 2, BASSO 1.

**NON PULITO**

## Script del rilievo 1
Si lancia con `python -I`. La trasformazione è applicata direttamente al FNX-IR; il chip intero su 2 FPGA non è stato compilato.

```python
import sys,random
B='/home/claude/fenvix/lab/rtl-fpga/'
sys.path[:0]=[B+'fase2/compilatore',B+'fase1/fnxir']
import anticipa,fnx
from interprete import Interprete
f=fnx.Fnx(); f.nome,f.clock='c','clk'
key=f.ingresso('key',32); d=f.ingresso('d',8)
p=f.registro('ptr',4,0); m=f.memoria('m',8,16,'m')
en=f.op('eq',1,[key,f.op('const',32,[],[0xC0DE1234])])
f.prossimo(p,p); wa=f.op('extract',4,[d],[0])
f.scrivi(m,en,wa,d); f.uscita('q',f.op('memr',8,[m,p]))
f=fnx.leggi_testo(f.testo()); g,n=anticipa.anticipa(f)
def run(c,unlock,seed):
    r=random.Random(seed);a,b=Interprete(f),Interprete(g);dep=bad=0;first=None
    ia={x['nome']:i for i,x in f.regs.items()}['ptr'];ib={x['nome']:i for i,x in g.regs.items()}['ptr']
    for k in range(c):
        if r.random()<.1:
            v=r.randrange(16);a.R[ia]=v;b.R[ib]=v;dep+=1
        i={'key':0xC0DE1234 if unlock and k<200 else r.getrandbits(32),'d':r.getrandbits(8)}
        a.imposta(i);b.imposta(i);x,y=a.valuta(),b.valuta()
        if x!=y: bad+=1;first=first or (k,x,y)
        a.fronte();b.fronte()
    return dep,bad,first
for s in range(3): print('ingressi a caso, 8000 cicli: depositi, cicli diversi, primo',run(8000,False,s))
print('con la chiave (il banco vero):',run(8000,True,0))
```
