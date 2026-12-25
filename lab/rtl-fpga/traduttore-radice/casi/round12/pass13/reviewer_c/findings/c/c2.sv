package pp; typedef enum logic [1:0] {A,B,C} st; function automatic logic [7:0] g(input logic [7:0] x); return x ^ 8'h55; endfunction endpackage
module c2s import pp::*; (input clk, input logic [7:0] a [2], output logic [7:0] q [2]);
  always_ff @(posedge clk) for (int k=0;k<2;k++) q[k] <= g(a[k]); endmodule
module c2 import pp::*;(input clk, input [7:0] a, b, output [7:0] q, output st s);
  logic [7:0] i [2], o [2]; assign i[0]=a; assign i[1]=b; c2s u(.clk, .a(i), .q(o)); assign q = o[0]+o[1];
  st n; always_comb case (s) A: n=B; B: n = a[0]?C:A; default: n=A; endcase
  always_ff @(posedge clk) s <= n;
endmodule
