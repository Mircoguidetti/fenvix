module pr1(input clk, input rst_n, input [3:0] x, output [3:0] y, output [3:0] z, output [3:0] w);
  reg [3:0] n, m, k = 4'd3; reg r = 1'b1; reg s; initial s = 1; reg t; initial t = 1;
  always @* r = ~rst_n;
  always @* s = ~rst_n;
  always @(posedge clk or posedge r) if (r) n <= 4'd9; else n <= x;
  always @(posedge clk or posedge s) if (s) m <= 4'd9; else m <= x;
  always @(posedge clk or posedge t) if (t) k <= 4'd9; else k <= x;
  always @(posedge clk) t <= x[0];
  assign y = n; assign z = m; assign w = k;
endmodule
