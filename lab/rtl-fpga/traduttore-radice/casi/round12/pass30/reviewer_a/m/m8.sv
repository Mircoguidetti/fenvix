module m8(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][300]; wire [7:0] s [300]; assign s = m[0]; always_ff @(posedge clk) begin if (we) m[0][a[8:0]] <= d; m[1] <= sw ? m[0] : m[1]; y <= m[1][b[8:0]]; z <= s[b[8:0]]; end
endmodule
