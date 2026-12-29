module t(input [3:0] a, output [3:0] y, z, w); tri0 [3:0] p; tri1 [3:0] q; supply1 v; supply0 g; assign p=a[0]?a:4'bz; assign q=a[1]?a:4'bz; assign y=p; assign z=q; assign w={v,g,a[1:0]}; endmodule
