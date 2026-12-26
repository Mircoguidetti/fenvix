module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; assign v=a; always_comb begin y=v; begin: Q logic [3:0] u; u=v; y=y+u; end end wire [7:0] Q; assign Q=0; assign r=a+a[3:0];

endmodule
