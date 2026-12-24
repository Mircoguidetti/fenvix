module mon_f_bind(input clk, input [7:0] x, output reg [7:0] y); always @(posedge clk) y <= x; endmodule
module f_bind(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); always @(posedge clk) begin q <= d; p <= c; end endmodule
bind f_bind mon_f_bind m0(.clk(clk), .x(d), .y());
