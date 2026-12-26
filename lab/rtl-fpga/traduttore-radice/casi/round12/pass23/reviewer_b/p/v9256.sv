module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [64:0] p; assign p={a[0],w,a,b,w[15:0]}; assign y=64'({a[0],w,a,b,w[15:0]}>>>64)+64'(p>>>64); wire signed [64:0] q=$signed({a[0],w,a,b,w[15:0]})>>>64; wire signed [64:0] q2=$signed({a[0],w,a,b,w[15:0]})>>>70; always_comb begin y=0; y[31:0]=q[31:0]; y[63:32]=q2[40:9]; end assign r={64{a[0]}};

endmodule
