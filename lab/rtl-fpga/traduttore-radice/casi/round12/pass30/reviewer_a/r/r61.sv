module r61s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r61(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd174; localparam logic [7:0] L = 8'd152;
  wire [7:0] t0 = 8'd127; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r61s u(8'd63, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {(P[k0 +: 7] ^ t0[7 +: 2]), (L[8 +: 1] + P[7+0:7])};
  always_ff @(posedge clk) begin case ((b[1] == P[6+0:6])) (a | P): y0 <= a; (t1 < S.f[k0 +: 7]): y0 <= ~a; default: y0 <= (!a[6 +: 2]); endcase y1 <= fu((P[k0 +: 7] * P[6+1:6]), (S.f[7+2:7] ^ t1)); case ((1'b1 & a[k1])) (S.f[a[3:0]] >> b[1:0]): y2 <= a; (a[k0 +: 3] | S.f[8 +: 1]): y2 <= ~a; default: y2 <= (P[8+2:8] && k0); endcase end
endmodule
