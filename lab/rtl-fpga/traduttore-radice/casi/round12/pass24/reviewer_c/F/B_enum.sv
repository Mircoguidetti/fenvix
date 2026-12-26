module top(input [15:0] x, output [15:0] y, e);
  localparam logic [3:0] LEN [3] = '{9, 8, 7};   // sum on 4 bits: 8
  localparam logic [3:0][7:0] W = 32'h0403_0201;
  typedef struct packed { logic [8'(W >> 8) - 1:0] a; logic b; } t;
  enum logic [7:0] { ONE = 8'(W >> 16), TWO } st;
  assign y = {8'($bits(t)), 8'(TWO)}; assign e = {8'd3, 8'd4};
endmodule
