//# k
module t(input clk, input [7:0] a, output [15:0] o); wire signed [3:0] x = a[3:0]; wire [3:0] y = a[7:4]; assign o = {x * y, 4'(x) > y, x > $signed(y), (x < 0) ? 3'd1 : -x, 2'(x)}; endmodule
