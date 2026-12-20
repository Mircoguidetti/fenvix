// Rilettura del giro 8, revisore esterno (gstack/42): p7.v
module q(input clka, input rst, input [3:0] x, output [7:0] o0, output [3:0] o1);
  logic [1:0][3:0] pa;
  reg [3:0] t = 4'd0;
  always @(posedge clka or posedge rst) if (rst) pa <= 8'h5a; else pa <= pa;
  always @(posedge clka) t <= x;
  assign o0 = pa;
  assign o1 = t;
endmodule
