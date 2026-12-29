module t(input clk, input [2:0] n, input [2:0] k, input d, output reg [8:1] q); always @(posedge clk) {q[n+k]}<=d; endmodule
