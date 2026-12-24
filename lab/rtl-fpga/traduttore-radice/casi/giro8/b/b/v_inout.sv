module v_inout(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
wire [7:0] n; assign n = d; v_inout_c u(.clk(clk), .n(n), .q(q));
always @(posedge clk) p <= n;
endmodule
module v_inout_c(input clk, inout [7:0] n, output reg [31:0] q); always @(posedge clk) q <= n; endmodule
