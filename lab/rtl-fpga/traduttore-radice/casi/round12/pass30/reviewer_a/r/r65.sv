module r65s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r65(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd201; localparam logic [7:0] L = 8'd248;
  wire [7:0] t0 = 8'd111; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r65s u(8'd129, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[6+2:6] + t0[8 +: 1]) >> 2);
  always_ff @(posedge clk) begin y0 <= (((3'd5 == S.f[k0 +: 1]) | (1'b1 >> b[1:0])) >= $signed((t1 < L[7+6:7]))); if (({2{P[a[3:0]]}} >= (S.f[9+6:9] >> 1))) y1 <= (L[7 +: 2] >= t1[7+0:7]); else y1 <= b; if (((!a) < (P == t0))) y2 <= (P[k1] ? t1 : P[k1]); else y2 <= b; end
endmodule
