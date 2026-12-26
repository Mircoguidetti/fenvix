// idx3 neg dyn index
module t(input [7:0] a, output g, h); logic [3:-4] v; assign v = a; logic signed [2:0] i; assign i = a[2:0]; assign g = v[i]; assign h = a[3'(i + 4)]; endmodule
