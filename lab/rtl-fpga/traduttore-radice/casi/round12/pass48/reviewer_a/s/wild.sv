
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
assign y = {a[7:0] ==? 8'b1??0_1010, a[3:0] inside {1, [4:6]}};
endmodule
