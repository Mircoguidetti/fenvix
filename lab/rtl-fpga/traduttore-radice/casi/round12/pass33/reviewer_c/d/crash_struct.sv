typedef struct packed { logic signed [2:0] i; logic [4:0] u; } st;
module t(input clk, input st [1:0] f, input c, input [7:0] d, input [1:0] r, output [7:0] y);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) m[f[c].i] <= d;
  assign y = m[r];
endmodule
