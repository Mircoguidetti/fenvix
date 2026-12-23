module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a, b; reg r; always @* r = !rst_n; wire e = (rst_n == 1'b0);
  always @(posedge clk or posedge r) if (r) a <= 4'd5; else a <= x;
  always @(posedge clk or posedge e) if (e) b <= 4'd7; else b <= x;
  assign o0 = a; assign o1 = b;
endmodule
