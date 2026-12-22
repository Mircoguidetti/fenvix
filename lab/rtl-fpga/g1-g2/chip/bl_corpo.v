// Variante di chip/bl.v (revisori del giro 6): il fronte è nel corpo del blocco, non nella lista di sensibilità.
module bl(clk, q);
  input clk;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always begin
    @(posedge clk);
    q = q + 8'd1;
  end
endmodule
