module t_n9(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] n; always @* n <= y + d; always @(posedge clk) y <= n; endmodule
