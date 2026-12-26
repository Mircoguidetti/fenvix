module m11(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][4]; always_ff @(posedge clk) begin if (we) m[0][a[1:0]] <= d; if (sw) m[1][0:1] <= m[0][2:3]; m[1][2:3] <= m[0][0:1]; y <= m[1][b[1:0]]; z <= m[0][b[1:0]]; end
endmodule
