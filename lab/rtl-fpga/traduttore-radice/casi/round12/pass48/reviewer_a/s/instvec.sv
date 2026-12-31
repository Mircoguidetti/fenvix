module sub(input logic clk, input logic a, output logic y); always_ff @(posedge clk) y <= a; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
sub u[31:0](.clk, .a(a), .y(y));
endmodule
