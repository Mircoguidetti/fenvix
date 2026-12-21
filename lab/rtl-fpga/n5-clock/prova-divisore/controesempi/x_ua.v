// Rilettura del giro 8, revisione gstack (gstack/41): ua.v
// array non impaccato piccolo senza valore iniziale scritto solo con costanti
module q(input clk, input e, output [3:0] o9, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= 4'd5; m[1] <= 4'd6; end
  assign o0 = m[0]; assign o1 = m[1];
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
