module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] m [0:3]; always @(posedge clk) begin m[a[1:0]] <= m[b[1:0]] + 1; m[b[1:0]] <= m[a[1:0]] + b; end assign w = m[a[3:2]]; always @* q = m[0];
endmodule
