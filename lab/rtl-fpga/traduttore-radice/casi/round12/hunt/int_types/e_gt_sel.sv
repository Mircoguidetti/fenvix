module e_gt_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0][7:4]) - 32'(m[1][7:4])) > 32'(m[2][7:4]);
endmodule
