module t(input [7:0] a, b, input [2:0] c, output reg [7:0] y, z);
reg [7:0] tmp;
always @* begin if (c[0]) tmp = a + 1; y = c[0] ? tmp : b; end
always @* begin if (c[1]) tmp = b - 1; z = c[1] ? tmp : a; end
endmodule
