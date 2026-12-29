module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [15:0] v [-4:3]; always @(posedge clk) v[m % 4'sd3] <= a; always @* y = v[i[1:0]] ^ v[-1] ^ v[-2];
endmodule
