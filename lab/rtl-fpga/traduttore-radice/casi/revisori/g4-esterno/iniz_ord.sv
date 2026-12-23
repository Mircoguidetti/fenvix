module q(input clk, input [3:0] d, output [3:0] o, output [3:0] o2);
  reg [3:0] a = 4'd3, b = 4'd3;
  initial begin a = 4'd5; b = 4'd7; end
  initial b = 4'd1;
  always @(posedge clk) begin if (d[0]) a <= d; if (d[1]) b <= d; end
  assign o = a; assign o2 = b;
endmodule
