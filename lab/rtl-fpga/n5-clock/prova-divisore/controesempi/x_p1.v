// Rilettura del giro 8, revisore esterno (gstack/42): p1.v
module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] r2;
  reg [3:0] r2_1 = 4'd0;
  always @(posedge clka or posedge rst) if (rst) r2 <= 4'd13; else r2 <= r2;
  always @(posedge clka) r2_1 <= x;
  assign o0 = r2;
  assign o1 = r2_1;
endmodule
