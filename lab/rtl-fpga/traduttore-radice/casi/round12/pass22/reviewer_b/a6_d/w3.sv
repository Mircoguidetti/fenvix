module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3);
localparam logic [15:0] X=W+4'd8; localparam logic [3:0] W=4'd12; assign y=X; assign e=20; localparam int Z= W[3] ? W+4'd8 : 0; assign y1=Z; assign e1=20; localparam P2=(W+4'd8)>>1; assign y2=P2; assign e2=2; localparam logic [7:0] T[2]='{W+4'd8,W<<1}; assign y3={T[0],T[1]}; assign e3={8'd20,8'd24};
endmodule
