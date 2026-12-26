module r4s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r4(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd25; localparam logic [4:0] L = 5'd28;
  wire [4:0] t0 = 5'd25; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r4s u(5'd31, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((~|a) ? (t0[k1] >= L[-1 +: 7]) : (b & t1[k0 +: 3]));
  always_ff @(posedge clk) begin y0 <= (((P[k0 +: 1] | P[k0 +: 3]) == (k1 ^ P)) >= ((P[5 +: 7] < k0) && (t0[3+2:3] + L[a[3:0]]))); y1 <= $signed((b[1] - t1)); case ((t0[6+6:6] && S.f[5+2:5])) {t0[4+1:4], a[k0 +: 2]}: y2 <= a; $signed(P[k0 +: 7]): y2 <= ~a; default: y2 <= (P[k1] >> 1); endcase end
endmodule
