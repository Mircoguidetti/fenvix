module sub(input signed [15:0] p, input [15:0] q, output signed [3:0] o); assign o=p[3:0]^q[3:0]; endmodule
module t(input clk, input [7:0] a, output [15:0] y,e,y1,e1,y2,e2, y3,e3);
wire signed [3:0] s=a[3:0]; wire signed [15:0] w; wire [15:0] w2;
module_ m(s, s, y1, y2); assign e1={{12{s[3]}},s}; assign e2=e1;
sub u(s,8'd0,w); assign y=w; assign e={{12{s[3]}},s};
na n(a[3:0], w2); assign y3=w2; assign e3=e;
endmodule
module module_(input signed [15:0] p, input [15:0] q, output [15:0] o,r); assign o=p; assign r=q; endmodule
module na(i,o); input [3:0] i; output [3:0] o; reg signed [3:0] o; always @* o=i; endmodule
