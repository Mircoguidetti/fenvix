module r14s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r14(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd19; localparam logic [4:0] L = 5'd7;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r14s u(5'd15, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((b << b[1:0]) * (k1 | P[6 +: 7]));
  always_ff @(posedge clk) begin if (((~&L[k0 +: 3]) >= (S.f[k0 +: 1] | P[6 +: 2]))) y0 <= (b && L[a[3:0]]); else y0 <= b; y1 <= ({(!P[4+2:4]), (t1[k0 +: 2] != L[a[3:0]])} < ((t1[a[3:0]] | P[3 +: 7]) - (t0 & P[k1]))); y2 <= (((P[k1] >= P[k0 +: 2]) != {P[4+0:4], k1}) < (|(t0[6+2:6] << b[1:0]))); end
endmodule
