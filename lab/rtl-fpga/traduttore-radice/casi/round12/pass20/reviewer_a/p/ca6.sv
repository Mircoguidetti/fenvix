
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam W = 5; assign o = (W+1)'(a); assign e = a[5:0];
endmodule
