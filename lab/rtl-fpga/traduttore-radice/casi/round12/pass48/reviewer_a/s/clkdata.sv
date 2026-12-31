
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [1:0] c; always_ff @(posedge clk) c <= c + 1; wire ck = c[1]; always_ff @(posedge ck) y <= a;
endmodule
