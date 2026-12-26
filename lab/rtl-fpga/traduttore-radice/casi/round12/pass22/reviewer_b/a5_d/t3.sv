module t(input clk, input [7:0] a, output logic [7:0] y,y1,y2,y3);
reg c2=0; always @(posedge clk) c2<=~c2; reg c4=0; always @(posedge c2) c4<=~c4; always @(posedge c4) y<=y+1; always @(posedge clk) y1<=y; always @(posedge c2) y2<=y1; assign y3=y2^y;
endmodule
