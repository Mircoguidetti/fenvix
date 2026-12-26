module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [39:0] s={i,29'd0,8'(b[2:0])}; assign y={16'({a,b}>>s),16'({a,b}<<s),32'($signed({a,b,a,b})>>>s)}; wire big=i!=0; assign r={big?16'd0:16'({a,b}>>b[2:0]),big?16'd0:16'({a,b}<<b[2:0]),big?{32{a[7]}}:32'($signed({a,b,a,b})>>>b[2:0])};

endmodule
