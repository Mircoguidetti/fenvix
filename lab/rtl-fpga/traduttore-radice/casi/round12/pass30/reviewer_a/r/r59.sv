module r59s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r59(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd18; localparam logic [4:0] L = 5'd5;
  wire [4:0] t0 = 5'd28; wire [4:0] t1; wire [3:0] k0 = 4'd3, k1;
  r59s u(5'd29, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (~|(!S.f[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= fu((P[4+2:4] + a), (k0 * a[k1])); y1 <= (((t1[k1] < a[a[3:0]]) - (!P[a[3:0]])) ? ((L[5+6:5] == t0) == (t0[0] && t1)) : ((t1[5+6:5] >= t0[a[3:0]]) + (t0[a[3:0]] == L[3 +: 7]))); y2 <= (({2{a[2]}} ^ (L[4+0:4] << b[1:0])) ^ ((P[a[3:0]] == a[k0 +: 2]) == {2{L[a[3:0]]}})); end
endmodule
