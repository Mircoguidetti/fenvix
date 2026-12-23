// Chip di prova di G1 (revisori del giro 9): `unique case` senza tutti i casi. Il chip in Verilator controlla
// l'asserzione implicita e si ferma quando nessun caso va bene, il motore no: genera.py si deve fermare e dirlo.
module un(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk)
    unique case (d[1:0])
      2'd0: q <= 8'h11;
      2'd1: q <= 8'h22;
    endcase
endmodule
