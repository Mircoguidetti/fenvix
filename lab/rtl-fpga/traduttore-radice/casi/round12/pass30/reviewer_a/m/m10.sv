module m10(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][300]; always_ff @(posedge clk) begin y <= {7'd0, m[1] == m[0]}; if (we) m[a[9]][a[8:0]] <= d; if (sw) m[1] <= m[0]; z <= m[1][b]; end
endmodule
