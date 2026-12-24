module whole_parts(input clk, input rst_n, input s, input [0:0] a, input [1:0] b, input [7:0] d, output [7:0] y, output [7:0] z);
  logic [7:0] m [2][4], r [4], q [2][4];
  always_ff @(posedge clk) begin m[a][b] <= d; r <= m[a]; if (s) q[a] <= r; q[~a][b] <= d; end
  assign y = r[b], z = q[a][b];
endmodule
