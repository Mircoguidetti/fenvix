module w4(input clk, input [7:0] d, input a,b, output reg [7:0] c, output [7:0] y);
  wire [7:0] w = a ? d : 8'bz; assign w = b ? ~d : 8'bz; assign y = w;
  always @(posedge clk) c <= w;
endmodule
