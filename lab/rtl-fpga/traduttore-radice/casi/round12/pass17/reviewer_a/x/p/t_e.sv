module t_e(input clk, input [7:0] a, output logic [7:0] o); genvar i; for (i = 0; i < 8; i++) always_ff @(posedge clk) o[i+1] <= a[i]; endmodule
