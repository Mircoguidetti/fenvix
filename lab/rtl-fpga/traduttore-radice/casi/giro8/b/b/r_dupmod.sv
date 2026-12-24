module ch_r_dupmod(input clk, input [3:0] k, output reg [3:0] o); always @(posedge clk) o <= k; endmodule
module ch_r_dupmod(input clk, input [3:0] k, output reg [3:0] o); always @(posedge clk) o <= ~k; endmodule
module r_dupmod(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire [3:0] o; ch_r_dupmod u(clk, c, o); always @(posedge clk) begin q <= o; p <= d; end endmodule
