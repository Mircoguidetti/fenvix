// Rilettura del giro 8, revisore esterno (gstack/42): p5.v
module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] q;
  reg [3:0] t = 4'd0;
  always @(posedge clka or posedge rst) if (rst) q <= 4'd13; else q <= q;
  always @(posedge clka) t <= x;
  assign o0 = q;
  assign o1 = t;
endmodule
