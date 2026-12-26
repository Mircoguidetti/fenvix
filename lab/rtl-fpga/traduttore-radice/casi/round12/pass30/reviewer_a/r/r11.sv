module r11s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r11(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd221; localparam logic [7:0] L = 8'd196;
  wire [7:0] t0 = 8'd70; wire [7:0] t1; wire [3:0] k0 = 4'd0, k1;
  r11s u(8'd55, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {(t0[a[3:0]] - t0[k1]), (L[6+2:6] ^ t0[0])};
  always_ff @(posedge clk) begin if (((t1[k1] ^ t1[8+2:8]) + (P[8 +: 1] && P[9 +: 3]))) y0 <= (a + P[a[3:0]]); else y0 <= b; y1 <= fu((b < S.f[8 +: 7]), (P[7+1:7] >> b[1:0])); case ((S.f[a[3:0]] < t1[7+2:7])) (a[a[3:0]] != 3'd5): y2 <= a; (P[k1] - t0[0]): y2 <= ~a; default: y2 <= (t0 && S.f[a[3:0]]); endcase end
endmodule
