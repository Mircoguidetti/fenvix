"""Esperimento 3: crea le liste da cui il generatore pesca valori verosimili.
- parole inglesi vere con la loro frequenza reale (wordfreq), per il testo delle recensioni
- nomi e cognomi di 5 paesi, citta', user agent (Faker)
Uso: python3 make_pools.py <cartella_uscita>
"""
import sys, os
from wordfreq import top_n_list, word_frequency
from faker import Faker
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
with open(f"{out}/words.tsv", "w") as f:
    for w in top_n_list("en", 30000):
        f.write(f"{w}\t{word_frequency(w, 'en'):.3e}\n")
locs = {"US": "en_US", "IT": "it_IT", "DE": "de_DE", "FR": "fr_FR", "ES": "es_ES", "GB": "en_GB", "NL": "nl_NL", "PL": "pl_PL"}
Faker.seed(42)
with open(f"{out}/people.tsv", "w") as f:
    for cc, loc in locs.items():
        fk = Faker(loc)
        firsts = sorted(set(fk.first_name() for _ in range(4000)))
        lasts = sorted(set(fk.last_name() for _ in range(6000)))
        cities = sorted(set(fk.city() for _ in range(3000)))
        f.write(cc + "\tfirst\t" + "|".join(firsts) + "\n")
        f.write(cc + "\tlast\t" + "|".join(lasts) + "\n")
        f.write(cc + "\tcity\t" + "|".join(cities) + "\n")
fk = Faker("en_US")
with open(f"{out}/ua.txt", "w") as f:
    for _ in range(20000):
        f.write(fk.user_agent() + "\n")
with open(f"{out}/domains.txt", "w") as f:
    for _ in range(3000):
        f.write(fk.free_email_domain() if fk.random.random() < 0.7 else fk.domain_name() + "\n" if False else fk.domain_name())
        f.write("\n")
print("ok")
