module so_reset_start(input clk, rst_n, input [7:0] a, output logic [7:0] q); initial q = 8'h77; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h10; else q <= q + a; endmodule
