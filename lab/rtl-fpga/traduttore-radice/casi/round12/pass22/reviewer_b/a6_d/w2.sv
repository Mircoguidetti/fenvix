module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
localparam logic [3:0] W=4'd12; function automatic [31:0] f(input [15:0] x=W+4'd8); f=x; endfunction assign y=f(); assign e=20; assign y1=f(W+4'd8); assign e1=20;
wire [15:0] g; for (genvar i=0;i<16;i++) if (i<W+4'd8) assign g[i]=1; else assign g[i]=0; assign y2=g; assign e2=16'hffff; assign y3=$clog2(W+4'd8); assign e3=2; localparam X=W+4'd8; assign y4=X; assign e4=4;
endmodule
