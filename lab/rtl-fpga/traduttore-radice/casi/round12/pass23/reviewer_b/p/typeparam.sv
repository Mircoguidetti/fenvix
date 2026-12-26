module c #(type T=logic [3:0], parameter int N=2)(input [7:0] x, output [31:0] o); T q; assign q=T'(x); assign o=q+$bits(T)*N; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] p,q,s; c c1(a,p); c #(.T(logic signed [5:0])) c2(a,q); c #(.T(byte),.N(1)) c3(a,s); assign y={p[15:0],q[15:0],s[15:0]}; assign r={16'(a[3:0]+8),16'(a[5:0])+{{10{1'b0}},6'd0}+16'd12,16'(a+8)};

endmodule
