module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam W=4; if(1) begin: G localparam X=W; localparam W=8; logic [X-1:0] q; assign q=a; assign y=q; end assign r=a[3:0];

endmodule
