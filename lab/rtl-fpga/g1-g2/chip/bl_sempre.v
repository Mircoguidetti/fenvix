// Variante di chip/bl.v (revisori del giro 6): `initial forever` con il fronte nel corpo.
module bl(clk, q);
  input clk;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  initial forever @(posedge clk) q = q + 8'd1;
endmodule
