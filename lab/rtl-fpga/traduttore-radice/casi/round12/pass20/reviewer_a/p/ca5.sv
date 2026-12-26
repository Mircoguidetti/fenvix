
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam W = 5; assign o = W'(a) + W'(3); wire [4:0] z = a; assign e = z + 32'd3;
endmodule
