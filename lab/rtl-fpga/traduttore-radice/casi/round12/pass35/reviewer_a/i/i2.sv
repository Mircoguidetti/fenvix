module t(input clk, input [2:0] n, input [1:0] k, input [31:0] d, output reg [1:0] y); reg [8:1] m [0:1]; always @(posedge clk) begin m[k[0]]<=d; y<=m[k[1]][n+:2]; end endmodule
