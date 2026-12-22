// Chip di prova di G1 (revisore esterno del giro 8): un'asserzione concorrente dentro il chip. Il convertitore la scarta
// (`verif.clocked_assert`), il motore non la controlla: genera.py si deve fermare e dirlo.
module sva(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q <= q + d;
  assert property (@(posedge clk) q != 8'h03) else $error("sva: q vale 3");
endmodule
