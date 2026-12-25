module d5s(input [3:0] a, output [3:0] o); assign o = 4'd5; endmodule
module d5(input clk, input [3:0] a, output [3:0] y);
  wire [3:0] w; assign w = a & 4'd3; d5s u(.a, .o(w)); assign y = w;
endmodule
