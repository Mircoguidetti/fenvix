module v_unconn(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
wire [7:0] y; v_unconn_c u(.d(d), .e(), .y(y));
always @(posedge clk) begin q <= y; p <= 0; end
endmodule
module v_unconn_c(input [7:0] d, input [7:0] e, input f, output [7:0] y); assign y = d + e + f; endmodule
