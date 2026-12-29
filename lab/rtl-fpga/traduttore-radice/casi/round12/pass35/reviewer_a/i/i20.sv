module t(input clk, input [3:0] n, input [15:0] d, output reg [2:0] y); wire [1:16] v=d; always @(posedge clk) y<=v[n-:3]; endmodule
