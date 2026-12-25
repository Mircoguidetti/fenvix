module a3d_mixed(input clk, input a, input [1:0] b, input [1:0] c, input [3:0] d, output [3:0] o, output [11:0] row);
  logic [2:0][3:0] m [1:0][3:1];
  always_ff @(posedge clk) if (b != 0 && c != 3) m[a][b][c] <= d;
  assign o = (b != 0 && c != 3) ? m[~a][b][c] : 4'd0; assign row = b != 0 ? m[a][b] : 12'd0;
endmodule
