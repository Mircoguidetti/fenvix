module t(input clk, input signed [2:0] n, input [1:0] k, input [31:0] d, output reg y); reg [7:-8] m [0:1]; always @(posedge clk) begin m[k[0]]<=d; y<=m[k[1]][n]; end endmodule
