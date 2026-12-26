
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam W = 8; assign o = {{(W-8){a[7]}}, a}; assign e = a;
endmodule
