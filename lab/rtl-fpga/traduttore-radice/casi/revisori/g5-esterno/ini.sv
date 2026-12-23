module q(input clk, input [3:0] d, input en, output reg [3:0] o1, o2, o3, o4, o5, o6);
 wire [3:0] w = 4'd5;
 reg [3:0] b = w;
 reg [3:0] a = 4'd3;
 reg [3:0] c = a + 4'd1;
 reg [3:0] e; initial e = a;
 reg [3:0] f = 4'd2; initial f = f + 4'd1;
 reg [3:0] g; initial begin g = 4'd1; g = g + 4'd1; end
 reg [3:0] h; initial h <= 4'd6;
 always @(posedge clk) if (en) begin b <= d; a <= d+1; c <= d+2; e <= d+3; f <= d+4; g <= d+5; h<=d+6; end
 assign o1=b; assign o2=c; assign o3=e; assign o4=f; assign o5=g; assign o6=h;
endmodule
