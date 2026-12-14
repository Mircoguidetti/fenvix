# Secondo metodo: parto dal numero di Enel al dettaglio (110.000 $/MW-anno [U1013]) invece
# che dal prezzo d'asta x 365, e sommo giorno per giorno.
BEGIN { d = 110000/365; c = 0; for (g = 1; g <= 365; g++) c += 3.0*d
  printf "Costo (dettaglio Enel) PLC 3 MW: %.0f $/anno; risparmio 30%%: %.0f; fee 25%%: %.0f\n", c, c*0.30, c*0.30*0.25 }
