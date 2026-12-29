module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] m [0:15]; always @(posedge clk) begin if (en) m[a] <= b; q <= m[b]; end assign w = m[a];
endmodule
