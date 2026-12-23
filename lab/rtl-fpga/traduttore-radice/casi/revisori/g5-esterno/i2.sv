module q(input clk, input [3:0] d, input en, output reg [3:0] o1, output reg [7:0] o2, output [3:0] o3);
 reg [3:0] a = 4'd3; initial a = 4'd9;
 always @(posedge clk) if (en) a <= d;
 reg [7:0] b = 8'hA5; 
 always @(posedge clk) b[d[2:0]] <= en;
 reg [3:0] c; initial c = 4'd7; 
 always @(posedge clk) if (en) c <= d; 
 assign o1=a; assign o2=b; assign o3=c;
endmodule
