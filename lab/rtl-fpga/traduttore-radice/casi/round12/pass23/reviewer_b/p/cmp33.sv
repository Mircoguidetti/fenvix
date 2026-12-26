module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire signed [32:0] x={a[0],w}; assign y={x<33'sd5,x>-33'sd1,x==-1,x<b,$signed(x[32:0])>=sa}; assign r={a[0]||w<5,!a[0],a[0]&&w=='1,{a[0],w}<{25'd0,b},($signed({{31{a[0]}},a[0],w})>=64'(sa))};

endmodule
