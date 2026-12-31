module sub(input clk); logic [7:0] r; always_ff @(posedge clk) r <= t.c + 1; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] c; sub u(clk); always_ff @(posedge clk) c <= a[7:0]; assign y = u.r;
endmodule
