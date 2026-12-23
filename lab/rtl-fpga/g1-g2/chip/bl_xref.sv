// Chip di prova di G1 (revisore gstack del giro 8): l'uscita q scritta con `=` attraverso un nome gerarchico
// (`bl.q = s`, nell'albero di Verilator un VARXREF, non un VARREF). genera.py la deve vedere come `=`.
module bl(clk, q);
  input clk;
  output [7:0] q;
  logic [7:0] q = 8'h00;
  logic [7:0] s = 8'h00;
  always @(posedge clk) begin bl.q = s; s <= s + 8'd3; end
endmodule
