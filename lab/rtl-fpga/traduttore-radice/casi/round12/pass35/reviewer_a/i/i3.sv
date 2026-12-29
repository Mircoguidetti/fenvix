module t(input clk, input [2:0] n, input [1:0] d, output reg [8:1] q); reg r; always @(posedge clk) {q[n],r}<=d; endmodule
