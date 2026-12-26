module t(input clk, input [15:0] a,b, input c, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,y6,e6,y7,e7,y8,e8,y9,e9);
logic [3:0][3:0] v,w; assign v=a; assign w=b;
assign y=c?v:w; assign e=c?a:b; assign y1=c?v:8'd3; assign e1=c?a:3; assign y2=v>>1; assign e2=a>>1; assign y3=v>w; assign e3=a>b; assign y4=v inside {w,[16'h100:16'h8000]}; assign e4=a==b||(a>=16'h100&&a<=16'h8000);
assign y5=$clog2(v); assign e5=$clog2(a); assign y6=(v+w)>>1; assign e6=({16'd0,a}+b)>>1; assign y7=v%w[0]; assign e7=b[3:0]==0?0:a%b[3:0]; assign y8=$unsigned(v)+~w; assign e8=a+~{16'd0,b}; assign y9=v[2:1]+w[3:2]; assign e9={24'd0,a[11:4]}+b[15:8];
endmodule
