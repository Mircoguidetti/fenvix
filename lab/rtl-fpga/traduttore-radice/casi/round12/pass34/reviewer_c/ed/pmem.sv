module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [1:0] m [0:3]; always @(posedge clk) m[b[1:0]] <= a; always @(posedge m[1]) q <= q + 1;
endmodule
