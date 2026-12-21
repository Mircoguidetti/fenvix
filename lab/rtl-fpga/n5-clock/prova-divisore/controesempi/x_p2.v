// Rilettura del giro 8, revisore esterno (gstack/42): p2.v
module s(input clka, input [3:0] x, output [3:0] y);
  reg [3:0] r2 = 4'd0;
  always @(posedge clka) r2 <= x;
  assign y = r2;
endmodule
module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] r2;
  always @(posedge clka or posedge rst) if (rst) r2 <= 4'd13; else r2 <= r2;
  s u(.clka(clka), .x(x), .y(o1));
  assign o0 = r2;
endmodule
