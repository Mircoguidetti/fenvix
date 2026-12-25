module sn_two_blocks_mem(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:3]; logic [7:0] m [0:3];
  always_ff @(posedge clk) m[a[1:0]] <= a;
  always_comb begin x[0] = m[a[3:2]]; x[2] = m[x[1][1:0]] + 1; end
  always_comb begin x[1] = x[0] + 1; x[3] = m[x[2][1:0]] + x[2]; end
  assign y = x[3];
endmodule
