module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={3{a[1:0]}}+{2{sa}}; assign r=64'({a[1:0],a[1:0],a[1:0]})+64'({sa,sa});

endmodule
