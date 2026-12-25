module t(input clk, input [7:0] a, b, input [2:0] c, output reg [7:0] y, z);
integer i;
always @* begin y = b; if (c[0]) for (i = 0; i < 8; i = i + 1) y[i] = a[7-i]; end
always @* begin z = a; if (c[1]) for (i = 0; i < 4; i = i + 1) z[i] = b[3-i]; end
endmodule
