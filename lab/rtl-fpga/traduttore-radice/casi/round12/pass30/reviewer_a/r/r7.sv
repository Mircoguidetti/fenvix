module r7s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r7(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd242; localparam logic [7:0] L = 8'd80;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r7s u(8'd18, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[k0 +: 3] | L[a[3:0]]) ? (!t1[a[3:0]]) : (a[k0 +: 7] && P[k0 +: 3]));
  always_ff @(posedge clk) begin case ((b ? t0[k0 +: 7] : L[7 +: 7])) (k1 || t1[a[3:0]]): y0 <= a; {2{P[a[3:0]]}}: y0 <= ~a; default: y0 <= (t1[a[3:0]] ^ t1[8 +: 7]); endcase case ((P[a[3:0]] >> k1[1:0])) (!P[k0 +: 2]): y1 <= a; (S.f[7 +: 2] >= t0[k1]): y1 <= ~a; default: y1 <= (k0 + b); endcase case ((S.f[7+1:7] && t0[0])) (S.f[7 +: 2] + P[k1]): y2 <= a; (a | t1[k1]): y2 <= ~a; default: y2 <= (P[7 +: 3] - b[1]); endcase end
endmodule
