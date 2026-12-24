module x_cs1(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [3:0] n; reg x;
always_comb begin n = c; if (a && (n++ > 3)) x = 1; else x = 0; end
always @(posedge clk) begin q <= x; p <= n; end
endmodule
