module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef logic [7:0] T; generate if (1) begin: G T v; typedef logic [3:0] T; T u; assign v=a; assign u=a; assign y={v,u}; end endgenerate assign r={a,a[3:0]};

endmodule
