module t(input clk, input [2:0] p,r, input [7:0] d, output logic [7:0] o); logic [7:0] m[8][8]; always_ff @(posedge clk) m[p][r+1] <= d; assign o=m[r][p]; endmodule
