module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; enum int {A=8,B=1} e; always_comb e = d[0]?A:B; always_ff @(posedge clk) m[e] <= d; assign o=m[p]; endmodule
