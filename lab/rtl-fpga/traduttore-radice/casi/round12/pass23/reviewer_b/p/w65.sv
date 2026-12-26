module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [64:0] p; assign p={a[0],w,w}; assign y={p>>64,p[64:33]==w,p<{1'b1,64'd0},p+65'd1==0,^p,&p,|p,-p==p,~|p}; wire [63:0] h={w,w}; assign r={65'(a[0]),({a[0],w[31:1]}==w),!a[0],a[0]&&h=='1,a[0],a[0]&&h=='1,a[0]||h!=0,h==0,!(a[0]||h!=0)};

endmodule
