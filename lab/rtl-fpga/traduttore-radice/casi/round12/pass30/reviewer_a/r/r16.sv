module r16s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r16(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd248; localparam logic [7:0] L = 8'd169;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r16s u(8'd189, 4'd8, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[a[3:0]] & t1[a[3:0]]) ^ (k1 * P[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= (((a[2] & P[k0 +: 2]) * (S.f[a[3:0]] + 1'b1)) ? ((a[9 +: 3] < L[2+6:2]) ? {2{t0[8 +: 1]}} : (k1 + L[k0 +: 2])) : ((~|P[a[3:0]]) * (!S.f[a[3:0]]))); y1 <= {(P != L[k0 +: 3]), (S.f[9+2:9] | 1'b1)}; y2 <= (((P - P[9+1:9]) * (L[9 +: 1] * t1[7+6:7])) || ((t1 == a[2]) + (1'b1 ? P : P[k1]))); end
endmodule
