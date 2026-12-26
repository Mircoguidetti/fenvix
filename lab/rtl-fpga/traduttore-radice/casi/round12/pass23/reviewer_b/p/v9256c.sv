module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire signed [96:0] q=$signed({a[0],w,w,a,b,w[15:0]})>>>96; wire signed [32:0] q2=$signed({a[0],w})>>>32; wire signed [32:0] q3=$signed({a[0],w})>>>40; assign y={q[31:0],q2[15:0],q3[32:17]}; assign r={64{a[0]}};

endmodule
