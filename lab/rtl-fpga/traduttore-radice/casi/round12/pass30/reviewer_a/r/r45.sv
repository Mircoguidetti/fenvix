module r45s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r45(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd234; localparam logic [7:0] L = 8'd34;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd0, k1;
  r45s u(8'd35, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((!t0[0]) >= $signed(S.f[7 +: 3]));
  always_ff @(posedge clk) begin y0 <= (($signed(P[6+2:6]) - {t0[6 +: 7], P[k0 +: 3]}) ? ((P[k0 +: 1] | t1[6 +: 3]) * (!P[6 +: 3])) : ((!a[2]) < {P[a[3:0]], t0[2 +: 7]})); case ((t1[k1] ^ L[6 +: 3])) {t1[k1], 3'd5}: y1 <= a; {a[2], S.f[6 +: 2]}: y1 <= ~a; default: y1 <= (t1[k1] + t0); endcase y2 <= (((t0[8 +: 1] == S.f[a[3:0]]) << k1[1:0]) != ((P[k1] & P[k0 +: 3]) >> k1[1:0])); end
endmodule
