
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
wire ck = en ? clk : i[0]; always_ff @(posedge ck) y <= a;
endmodule
