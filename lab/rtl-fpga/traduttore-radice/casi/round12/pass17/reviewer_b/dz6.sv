module dz6(input clk, input [7:0] x, output [15:0] a, output [15:0] b, output [15:0] c, output logic [15:0] r, output [15:0] e);
  // a test configuration written with wires
  wire [15:0] freq = 16'd1000; wire [15:0] off = 16'd0;
  assign a = freq / off + 16'd3;
  wire [15:0] lim = freq / off; assign b = lim + 16'd3;
  assign c = freq % off + 16'd3;
  always_ff @(posedge clk) r <= freq / off + x;
  assign e = {8'd1, 8'(freq / off)};
endmodule
