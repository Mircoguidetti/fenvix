module x_tdmem(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
typedef logic signed [7:0] s8; s8 m [0:3];
always @(posedge clk) m[i] <= d;
always @(posedge clk) begin q <= (m[c[1:0]][7:4] >= m[c[3:2]][3:0]); p <= 0; end
endmodule
