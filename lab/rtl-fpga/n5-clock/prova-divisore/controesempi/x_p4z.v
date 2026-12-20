// Rilettura del giro 8, revisore esterno (gstack/42): p4z.v
module q(input clka, input rst, input [3:0] x, output reg [3:0] o0, output [3:0] o1);
  reg [3:0] t = 4'd0;
  always @(posedge clka or posedge rst) if (rst) o0 <= 4'd0; else o0 <= o0;
  always @(posedge clka) t <= x;
  assign o1 = t;
endmodule
