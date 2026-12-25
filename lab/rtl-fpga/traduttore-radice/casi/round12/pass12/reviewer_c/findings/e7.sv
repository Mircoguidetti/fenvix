package e7_p; function automatic logic [3:0] div(input logic [3:0] n, d); return n / d; endfunction endpackage
module e7(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] w);
  import e7_p::*;
  typedef struct packed {logic [1:0] h, l;} s_t; s_t s; assign s = a;
  always_ff @(posedge clk) y <= div({s.h, s.l}, a);
  assign w = y ^ 4'(e7_p::div(a, 4'd3));
endmodule
