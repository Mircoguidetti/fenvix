//C clk=2
module a_range(input clk, input [0:15] a, input [23:8] b, input signed [3:-4] c, input [4:0] i, output reg [0:15] x, output reg [-1:-8] y, output reg [15:0] z);
 always @(posedge clk) begin x[i[3:0] +: 4] <= a[3:6]; y[-(i[2:0]) - 1 -: 1] <= b[i[3:0]+8]; z <= c[i[2:0] - 4 +: 3] + b[23 -: 4]; if (i == 31) x <= a; end
endmodule
