module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [7:-8] v; wire signed [3:0] k = m % 4'sd3; always @* begin v = 0; v[k] = 1; y = v; end
endmodule
