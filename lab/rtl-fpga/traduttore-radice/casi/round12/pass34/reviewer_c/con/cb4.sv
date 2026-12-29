module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [2:0] i; always @* begin i = b; q = 0; {i, q[i]} = {a[2:0], en}; end assign w=i;
endmodule
