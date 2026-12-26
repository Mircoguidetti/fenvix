// sc3 localparam W = W+1
module t(input [7:0] a, output logic [7:0] g, h); localparam W = 3; if (1) begin : b localparam W = W + 1; assign g = a[W-1:0]; end assign h = a[3:0]; endmodule
