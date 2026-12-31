
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_ff @(posedge clk or posedge rst) if (rst) y <= b; else y <= a;
endmodule
