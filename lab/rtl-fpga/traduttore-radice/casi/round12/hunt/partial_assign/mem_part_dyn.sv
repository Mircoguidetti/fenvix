module mem_part_dyn(input clk, input [1:0] a, b, input [2:0] p, input [7:0] d, output [31:0] o);
  logic [31:0] m [0:3];
  always_ff @(posedge clk) begin m[a][4*p +: 4] <= d[3:0]; m[b][p] <= d[7]; end
  assign o = m[b];
endmodule
