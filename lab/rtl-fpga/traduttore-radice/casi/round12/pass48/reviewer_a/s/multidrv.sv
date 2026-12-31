
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] r; always_ff @(posedge clk) r[15:0] <= a[15:0]; always_ff @(posedge clk) r[31:16] <= b[15:0]; assign y = r;
endmodule
