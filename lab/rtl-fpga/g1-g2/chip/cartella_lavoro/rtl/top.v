// Chip di prova del giro 23 (revisore esterno, MEDIO): senza -I Verilator cerca l'include nella cartella di lavoro
// (chip/cartella_lavoro/cfg.vh, 05), non accanto al file (chip/cartella_lavoro/rtl/cfg.vh, 01): genera.py deve fare
// lo stesso, chiamato da chip/cartella_lavoro
`include "cfg.vh"
module ord2(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
