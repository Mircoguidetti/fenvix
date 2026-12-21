// Rilettura del giro 8, revisione gstack (gstack/41): n3.v
// nome comune in due moduli: cnt del modulo q vale solo 4 o tiene se stesso (sparito), u.cnt resta
module sub(input clk, input [3:0] d, output [3:0] o);
  reg [3:0] cnt = 4'd0;
  always @(posedge clk) cnt <= cnt + d;
  assign o = cnt;
endmodule
module q(input clk, input [3:0] d, input e, output [3:0] o0, output [3:0] o1);
  reg [3:0] cnt;
  always @(posedge clk) if (e) cnt <= 4'd4;
  sub u(clk, d, o1);
  assign o0 = cnt;
endmodule
