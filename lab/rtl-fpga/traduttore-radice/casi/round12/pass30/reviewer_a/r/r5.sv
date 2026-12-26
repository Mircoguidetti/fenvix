module r5s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r5(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6188; localparam logic [12:0] L = 13'd5315;
  wire [12:0] t0 = 13'd3947; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r5s u(13'd3210, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((&S.f[k1]) ? (b[1] ? P[k1] : a[k1]) : (P[13 +: 2] || t1[a[3:0]]));
  always_ff @(posedge clk) begin if (((a[a[3:0]] != P[k0 +: 3]) == (a[2] ? t0[k0 +: 3] : S.f[k0 +: 3]))) y0 <= (L[k0 +: 2] == t1[14 +: 3]); else y0 <= b; y1 <= (!(L[11 +: 7] >= S.f[k0 +: 2])); y2 <= fu((t0[0] | P[k1]), {2{3'd5}}); end
endmodule
