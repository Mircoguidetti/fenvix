// Rilettura del giro 8, revisione gstack (gstack/41): bl.v
// variabile del modulo scritta solo con '=' in un blocco con fronte e nominata solo lì, senza valore iniziale:
// tiene il valore fra due fronti e può valere solo 4 o se stessa
module q(input clk, input c, output [3:0] o0);
  reg [3:0] t;
  reg [3:0] r = 4'd0;
  always @(posedge clk) begin if (c) t = 4'd4; r <= t; end
  assign o0 = r;
endmodule
