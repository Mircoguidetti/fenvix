module v_implnet(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
v_implnet_c u(.d(d), .y(foo)); assign bar = d;
always @(posedge clk) begin q <= foo; p <= bar; end
endmodule
module v_implnet_c(input [7:0] d, output [7:0] y); assign y = d + 1; endmodule
