module sub(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y <= a + 1; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [4], n [4]; assign m = '{a[7:0], a[15:8], b[7:0], b[15:8]}; sub u[4](.clk(clk), .a(m), .y(n)); assign y = {n[0], n[1], n[2], n[3]};
endmodule
