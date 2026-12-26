module m4(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [3][2][300]; always_ff @(posedge clk) begin if (we) m[a[9]][0][a[8:0]] <= d; if (sw) m[2][1] <= m[1][0]; if (sw && we) m[0] <= m[2]; y <= m[2][1][b[8:0]]; z <= m[0][1][b[8:0]]; end
endmodule
