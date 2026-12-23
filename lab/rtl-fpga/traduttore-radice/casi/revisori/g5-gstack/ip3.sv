module q(input clk, input [3:0] d, output [7:0] o, output [3:0] c);
  reg [7:0] a; reg [3:0] k; initial k = 4'd5;
  always @(posedge clk) a <= {d,d};
  assign o = a; assign c = k;
endmodule
