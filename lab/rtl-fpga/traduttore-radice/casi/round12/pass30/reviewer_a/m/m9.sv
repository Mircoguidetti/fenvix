module m9(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
typedef struct packed {logic [2:0] p; logic [4:0] q;} S; S m [2][260]; always_ff @(posedge clk) begin if (we) m[0][a[7:0]].q <= d[4:0]; if (sw) m[1] <= m[0]; y <= m[1][b[7:0]]; z <= m[0][b[7:0]].p; end
endmodule
