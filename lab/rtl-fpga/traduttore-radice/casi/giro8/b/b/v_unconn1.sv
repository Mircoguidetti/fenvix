module v_unconn1(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
wire [7:0] y; v_unconn1_c u(.d(d), .e(), .y(y));
always @(posedge clk) begin q <= y; p <= 0; end
endmodule
module v_unconn1_c(input [7:0] d, input [7:0] e, input f, output [7:0] y); assign y = (e == 0) ? d : (&e & f) ? 8'd1 : ~d; endmodule
