module t(input clk, input [31:0] a, input [15:0] b, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3, output logic [9:0] y4,e4,y5,e5,output logic y6,e6);
assign y={<<byte{a}}; assign e={a[7:0],a[15:8],a[23:16],a[31:24]}; assign y1={<<8{a[15:0],b}}; assign e1={b[7:0],b[15:8],a[7:0],a[15:8]};
always_comb {<<8{y2}}=a; assign e2=e; always_comb {>>{y3[7:0],y3[31:8]}}=a; assign e3={a[23:0],a[31:24]};
assign y4={<<4{a[9:0]}}; assign e4={a[3:0],a[7:4],a[9:8]}; always_comb {<<4{y5}}=a[9:0]; always_comb begin e5={a[9:6]*0}; e5[3:0]=a[9:6]; e5[7:4]=a[5:2]; e5[9:8]=a[1:0]; end
assign y6=({<<{b}}==a[15:0]); always_comb begin e6=1; for(int i=0;i<16;i++) if (b[i]!=a[15-i]) e6=0; end
endmodule
