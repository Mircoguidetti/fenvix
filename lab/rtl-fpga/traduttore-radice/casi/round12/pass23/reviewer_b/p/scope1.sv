package p; localparam X=1; localparam Y=5; endpackage package q; localparam X=2; endpackage
module c import p::*; import q::X; (output [7:0] o); assign o=X; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] o; c cc(o); assign y=o; assign r=2;

endmodule
