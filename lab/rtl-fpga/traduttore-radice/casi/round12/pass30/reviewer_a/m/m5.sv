module m5(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][300]; logic [7:0] k [300]; always_ff @(posedge clk) begin if (we) m[0][a[8:0]] = d; if (sw) m[1] = m[0]; y <= m[1][b[8:0]]; z <= k[b[8:0]]; if (!sw) k <= m[1]; end
endmodule
