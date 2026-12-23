// File di G1 compilato prima di chip/macro_header/macro_header.v (revisore gstack del giro 21, BASSO): include lo
// stesso header e poi toglie MH_VELOCE. Il chip salta il suo header e prende l'altro ramo; il guscio non si deve
// costruire, con il nome della guardia e della macro.
`include "cfg_mh.vh"
`undef MH_VELOCE
