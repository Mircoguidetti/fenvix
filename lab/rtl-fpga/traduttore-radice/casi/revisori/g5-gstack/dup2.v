module s(input clk, input rst, input en, output reg [3:0] c);
always @(posedge clk) if (rst) c <= 0; else if (en) c <= c + 1;
endmodule
module t(input clk, input rst, input en, output [3:0] y, output [3:0] z);
s u1(clk, rst, en, y); s u2(clk, rst, en, z);
endmodule
