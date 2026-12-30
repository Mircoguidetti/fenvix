`define SUM(p, q) (3'(p) + 3'(q))
module m04(input logic clk, input logic [1:0] u, w, input logic [7:0] d, output logic [31:0] y);
  logic [7:0] m [4];
  always_ff @(posedge clk) if (w < 2) m[(3'(u) + 3'(w))] <= d;
  assign y = {m[3], m[2], m[1], m[0]};
endmodule
