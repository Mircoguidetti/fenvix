module t(input clk, input [3:0] n, input [3:0] k, input [15:0] d, output reg y); wire [16:1] v=d; always @(posedge clk) y<=v[n*k]; endmodule
