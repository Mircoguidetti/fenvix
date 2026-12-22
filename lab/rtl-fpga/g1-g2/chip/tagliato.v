// Chip di prova di G1 (revisore esterno del giro 10): bit letto con l'indice `{en, d[6:4]}` (4 bit) su un vettore di
// 8 bit. Nell'albero di Verilator l'indice è già tagliato a 3 bit, quindi il controllo del sorgente non lo vede, e il
// convertitore non lo dice: lo deve prendere il confronto con Verilator a ingressi a caso, e genera.py si deve fermare.
module tg(clk, d, en, q);
  input clk;
  input [7:0] d;
  input en;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q <= {7'b0, d[{en, d[6:4]}]};
endmodule
