module t(input clk, input [2:0] s, output [63:0] y,e); wire [2:0] sel=s; localparam W=3; assign y = {W{s[0]}}; assign e={3{s[0]}}; endmodule
