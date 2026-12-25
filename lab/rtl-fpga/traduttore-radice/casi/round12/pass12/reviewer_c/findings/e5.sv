// the division goes into an instance port, through a hierarchical name, and out of another instance
module e5_leaf #(parameter K = 0) (input [3:0] p, input [3:0] q, output [3:0] r); assign r = p / (q ^ 4'(K)); endmodule
module e5(input clk, input [3:0] a, output logic [3:0] y, output logic z);
  wire [3:0] r0, r1;
  e5_leaf #(0) u0(.p({a[3:2], a[1:0]}), .q(a), .r(r0));
  e5_leaf #(5) u1(.p({a[3:2], a[1:0]}), .q(a), .r(r1));
  always_ff @(posedge clk) y <= u0.r ^ u1.r;
  assign z = ^u0.r;
endmodule
