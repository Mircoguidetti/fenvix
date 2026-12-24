import re
PLAN='/home/claude/fenvix/docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md'
t=open(PLAN).read()
s=' '.join(t[re.search(r'^## 2\.',t,re.M).start():re.search(r'^## 3\.',t,re.M).start()].split())
F,N='faults','not a rule'
P=[
("## 2.",N,"title"),
("1. **X.**",F,"X counts twice; the exchange does not reach the compiler; the period forgets L"),
("Se si dà anche il costo",N,"says to whoever gives X how to count it"),
("Di serie 0:",F,"with X = 0 a cost per row changes the choice; with X = 0 the files have other names"),
("(per l'ISA v4",N,"what X = 0 means for the v4 ISA"),
("2. **Tempi.**",F,"the XSENDs weigh as today; every node weighs more, not only the XSENDs"),
("Vale anche nei giri",F,"after a new partition the XSENDs weigh as today; when trees are moved the XSENDs weigh as today"),
("3. **Periodo**",F,"the period forgets L; X counts twice; own pace: only the end of the last pair"),
("Una FPGA che non manda",F,"an FPGA that sends nothing waits for the exchange"),
("Il periodo della macchina è",F,"the period is that of the first FPGA"),
("Il rapporto scrive anche il periodo",F,"own pace: an FPGA does not wait for itself; own pace: the longest wait instead of the mean of the loop; own pace: only the end of the last pair"),
("Non è mai più lungo",N,"follows from the rules before (looked at by `program`); what is not counted, with the measurement"),
("VCPL e periodo restano",F,"the exchange is in the VCPL"),
("Con X > 0 può essere",N,"what it costs, with the measurement"),
("4. **Scelta.**",F,"the schedule of today is no longer a candidate; the XSENDs weigh as today"),
("Con X piccolo il primo",N,"why, with the measurement"),
("Per ogni FPGA vince",F,"the shortest VCPL wins, not the shortest period; the same period: the VCPL does not count; the same period: the schedule that sends early wins"),
("**Con `--sposta`**",F,"trees are moved in the FPGA with the longest VCPL; trees are kept if the VCPL goes down, not the period; moving trees looks at the VCPL; when trees are moved the XSENDs weigh as today; with trees moved, the road of today is not tried"),
("Si tiene il programma",F,"with trees moved, the road of today always wins; the same period of the two roads: that of today loses"),
("Senza, il programma",N,"why, with the measurement"),
("`sposta.py` decide",F,"moving trees looks at the VCPL; the exchange is in the VCPL"),
("Con X > 0 i file",F,"two candidates in the same file; the two roads write the same file"),
("5. **Lotti.**",F,"a word also in a second batch; a word in no batch"),
("Al più K lotti",F,"one batch more than allowed; other limits for --batches; another default for --batches"),
("- **La linea è una",F,"a line for every pair; the line is always free"),
("Un lotto occupa la linea",F,"no header row; rows of 16 words; costs rounded"),
("- Si tagliano",F,"one batch more than allowed; one group only; a word at a cut goes in the next batch"),
("I lotti dello stesso gruppo",F,"the batches of a group in another order"),
("`fine(i) =",F,"the line is always free; the first cut that comes, not the lowest end; the same end with more batches"),
("Con costo 0 esce",F,"with cost 0, batches cut for nothing"),
("Si cerca la fine",N,"why"),
("- **Perché serve:**",N,"why, with the measurements"),
("- Quanto manca al meglio",F,"another distance from the bound"),
("6. **Ordine delle voci.**",F,"words in the order of the slots; in the same cycle, the last core first"),
("Senza, la raccolta",N,"why"),
("7. **Uscita.**",F,"another word in the batches; places missing; the file of the batches is not written"),
("**Senza `scadenza`:**",F,"batches with a deadline"),
("Il programma `.fnxp`",N,"what does not change: test L1 (`golden.py --against`)"),
("Con F = 1, o",F,"without words to send there is a batch all the same"),
("`togli_vecchi` toglie",F,"the old file of the batches stays; the file of the batches is written before the check"),
("8. **Controllo",F,"the batches are not checked; in memory, errors of the batches do not stop; on disk, errors of the batches do not stop"),
("Legge le istruzioni finite",F,"the check does not look at the place of a word; the check does not look at the order; the check does not look for missing words; the check does not look for words sent twice; the check does not look at which word it is"),
("al più K lotti per coppia;",F,"the check does not count the batches of a pair"),
("al più 255 righe",F,"batches of any length pass the check; rows counted for one copy"),
("i due periodi rifatti",F,"the check does not look at the periods"),
("passi di raccolta",F,"steps against the period of one FPGA; any number of steps passes the check; the collection takes 7 words at a time"),
("coda di un core",F,"any queue passes the check; a place in the queue is free at once"),
("Un errore ferma",F,"in memory, errors of the batches do not stop; on disk, errors of the batches do not stop"),
("I limiti del solo core",F,"the limits of the v4 core only warn; the limits stop the program of today too"),
]
at=[];x=0
for m,*_ in P:
    i=s.find(m,x); assert i>=0,m
    at.append(i); x=i+1
assert at[0]==0
out=["# All of §2 of PIANO-lotti-invii.md, in pieces, in the order of the plan: checked by `coverage_check.py rules`.","# [faults] the rules of the piece are proved by these faults of `test_batches.py`, which break them; [not a rule] the reason.",""]
for (m,k,v),a,b in zip(P,at,at[1:]+[len(s)]):
    out+= [f'[{k}] {v}', '> '+s[a:b].strip(), '']
open('rules_batches.txt','w').write('\n'.join(out))
