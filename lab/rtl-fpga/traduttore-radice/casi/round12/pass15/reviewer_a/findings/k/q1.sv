module t(input [7:0] a, b, input [2:0] c, output reg [7:0] y, z);
reg [7:0] tmp;
always @* begin y = b; if (c[0]) begin tmp = a + 1; y = tmp; end end
always @* begin z = a; if (c[1]) begin tmp = b - 1; z = tmp; end end
endmodule
