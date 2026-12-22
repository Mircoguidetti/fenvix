// Chip di prova di G1 (revisore esterno del giro 8): memoria di 8 parole scritta con un indice di 4 bit. Fuori misura il
// Verilog ignora la scrittura, CIRCT la porta su un indirizzo valido: il convertitore lo accetta con l'avviso H6.
// genera.py si deve fermare e dirlo; con --accetta-rapporto fa il guscio e scrive l'avviso nel resoconto e nel modulo.
module mw(clk, wa, ra, d, q);
  input clk;
  input [3:0] wa;
  input [2:0] ra;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] mem [0:7];
  always @(posedge clk) begin
    mem[wa] <= d;
    q <= mem[ra];
  end
endmodule
