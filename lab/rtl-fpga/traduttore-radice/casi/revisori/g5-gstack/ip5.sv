module q(input clk, input [3:0] d, output [3:0] o, output [3:0] c);
  reg [3:0] a = 4'd3; reg [3:0] k = 2; initial if (a == 3) k = 4'd5;
  always @(posedge clk) begin a <= d; if (d[0]) k <= d; end
  assign o = a; assign c = k;
endmodule
