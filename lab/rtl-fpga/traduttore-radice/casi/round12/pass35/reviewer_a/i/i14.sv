module t(input clk, input [2:0] n, input [15:0] d, output reg y); wire [16:1] v=d; always @(posedge clk) y<=v[{n,1'b1}+n]; endmodule
