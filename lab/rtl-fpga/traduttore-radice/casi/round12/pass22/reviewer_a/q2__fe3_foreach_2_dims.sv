// fe3 foreach 2 dims
module t(input [31:0] s, output logic [7:0] g, h); logic [0:3][7:0] m; assign m = s;
always_comb begin g = 0; foreach (m[i,j]) if (m[i][j]) g = i * 8 + j; end
always_comb begin h = 0; for (int i = 0; i < 4; i++) for (int j = 7; j >= 0; j--) if (m[i][j]) h = i * 8 + j; end endmodule
