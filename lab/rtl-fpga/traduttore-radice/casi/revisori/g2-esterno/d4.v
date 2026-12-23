module t(input clk, input [2:0] i, input [7:0] d, input we, output reg [7:0] q, output reg [7:0] p);
 reg [7:0] m [2:6]; always @(posedge clk) begin if (we) m[i] <= d; q <= m[i]; end always @* p = m[i] + 1; endmodule
