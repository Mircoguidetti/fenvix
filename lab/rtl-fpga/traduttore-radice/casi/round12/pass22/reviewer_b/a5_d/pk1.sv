module t(input clk, input [15:0] a,b, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,y6,e6,y7,e7,y8,e8,y9,e9);
logic [3:0][3:0] v,w; assign v=a; assign w=b;
assign y=v+w; assign e={16'd0,a}+b; assign y1=v*w; assign e1={16'd0,a}*b; assign y2=v<<w[0]; assign e2={16'd0,a}<<b[3:0]; assign y3=32'(v+w); assign e3=e;
assign y4=b<<v; assign e4=a<32?b<<a[4:0]:0; assign y5={v+w}; wire [15:0] ab=a+b; assign e5=ab; assign y6=$countones(v); assign e6=$countones(a); assign y7=$signed(v); assign e7={{16{a[15]}},a};
always_comb case(v) w: begin y8=1; end 16'h1234: begin y8=2; end default: y8=3; endcase always_comb e8=(a==b)?1:((a==16'h1234)?2:3);
assign y9={<<4{v}}; assign e9={a[3:0],a[7:4],a[11:8],a[15:12],16'd0};
endmodule
