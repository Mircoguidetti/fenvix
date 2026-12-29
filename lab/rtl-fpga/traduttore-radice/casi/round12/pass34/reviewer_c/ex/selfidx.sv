module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [1:0] m [0:3]; reg [1:0] i; always @(posedge clk) begin i = a; m[i] = b; i = m[i]; m[i] <= i + 1; q <= m[i]; end assign w={i,m[0]};
endmodule
