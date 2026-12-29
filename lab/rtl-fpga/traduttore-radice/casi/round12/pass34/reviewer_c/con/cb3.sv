module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [2:0] i; reg [7:0] m [0:7]; always @(posedge clk) begin {i, m[i]} = {a[2:0], b, a}; q = m[b[2:0]]; end assign w=i;
endmodule
