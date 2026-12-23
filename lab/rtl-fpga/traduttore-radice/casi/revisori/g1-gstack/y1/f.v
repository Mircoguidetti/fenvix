module q(input clk, input a, input b, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] n = 4'd9; reg [3:0] p = 4'd12;
  always @(posedge clk) n[0] <= x[0];
  always @(posedge clk) p[x[1:0]] <= x[3];
  assign o0 = n; assign o1 = p;
endmodule
