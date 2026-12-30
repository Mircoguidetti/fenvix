// the place is the sum of two pieces, written with a macro; one of the two is limited by the if
`define SUM(p, q) (3'(p) + 3'(q))
`define SUMB(p, q) ({1'b0, p[1:0]} + {1'b0, q[1:0]})
module m02(input logic clk, input logic [2:0] u, w, input logic [7:0] d, output logic [31:0] y);
  logic [3:0][7:0] m;
  always_ff @(posedge clk) if (w[1:0] < 2) m[({1'b0, u[1:0]} + {1'b0, w[1:0]})] <= d;
  assign y = m;
endmodule
