module m(input clk, input [3:0] a [2] = '{9, 8}, output logic [3:0] q);
  logic [3:0] r;
  initial r = a[1];
  always_ff @(posedge clk) r <= r + a[0]; assign q = r;
endmodule
module t(input clk, output [3:0] q);
  wire [3:0] w [2]; assign w[0] = 1; assign w[1] = 2;
  m u(.clk(clk), .a(w), .q(q));
endmodule
