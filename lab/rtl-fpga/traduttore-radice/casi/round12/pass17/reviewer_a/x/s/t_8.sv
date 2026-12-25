module t_8(input clk, input [7:0] a, output logic [95:0] o); wire [6:0] n = 92; always_ff @(posedge clk) o[n +: 8] <= a; endmodule
