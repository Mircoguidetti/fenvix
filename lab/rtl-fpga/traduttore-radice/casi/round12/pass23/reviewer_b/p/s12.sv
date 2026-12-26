module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] n; assign n=a; if (1) begin: G always_comb y=n; logic [7:0] n; assign n=b; end assign r=a[3:0];

endmodule
