module ch_c_unconn(input clk, input [3:0] x, output reg [3:0] y); always @(posedge clk) y <= x; endmodule
`unconnected_drive pull1
module c_unconn(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire [3:0] y; ch_c_unconn u(.clk(clk), .x(), .y(y)); always @(posedge clk) begin q <= y; p <= e; end endmodule
