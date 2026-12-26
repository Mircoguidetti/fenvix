module t #(parameter int ID=3)(input clk, input [63:0] a, output [63:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
localparam int T[2]='{5,7}; localparam F={T[0],T[1]}; assign y=F; assign e={32'd5,32'd7}; localparam G={ID,8'h55}; assign y1=G; assign e1='h355; localparam H={2{ID}}; assign y2=H; assign e2={32'd3,32'd3};
localparam J={8'hab,ID}; assign y3=J; assign e3={8'hab,32'd3}; localparam K={16'hbeef,16'h1,ID[15:0]}; assign y4=K; assign e4={48'hbeef00010003};
endmodule
