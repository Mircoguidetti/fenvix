module r29s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r29(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4719; localparam logic [12:0] L = 13'd7970;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd11, k1;
  r29s u(13'd3589, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((S.f[k0 +: 2] + t0));
  always_ff @(posedge clk) begin case ((1'b1 ? a[13 +: 2] : L[7+6:7])) {a[12 +: 1], k0}: y0 <= a; (t1[k1] | P[k0 +: 2]): y0 <= ~a; default: y0 <= (P[a[3:0]] < P[12+1:12]); endcase y1 <= ((a[k1] & a[14 +: 2]) & (|t1)); y2 <= (((a ^ t0[11+2:11]) < (k1 << 2)) ^ ((|a[12 +: 2]) || (P[12 +: 7] && 1'b1))); end
endmodule
