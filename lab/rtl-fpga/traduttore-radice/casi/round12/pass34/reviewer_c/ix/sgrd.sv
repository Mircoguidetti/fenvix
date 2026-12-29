module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [7:-8] v; always @(posedge clk) v <= a; always @* y = v[$signed(i[2:0])];
endmodule
