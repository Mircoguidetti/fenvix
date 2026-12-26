module r35s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r35(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6843; localparam logic [12:0] L = 13'd7350;
  wire [12:0] t0 = 13'd4364; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r35s u(13'd6947, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[13 +: 1] != S.f[7+6:7]) ? (a[k1] - P) : (t0[k1] == 3'd5));
  always_ff @(posedge clk) begin y0 <= (((P[13+1:13] < b) + (!P[k1])) - ((3'd5 & S.f[a[3:0]]) ^ $signed(P[a[3:0]]))); y1 <= fu((a[a[3:0]] >= a[14+0:14]), (!a[7+6:7])); if (({b, L[k0 +: 2]} ? (P[7+6:7] ? k0 : 1'b1) : (P[k0 +: 2] ^ a))) y2 <= (P[k0 +: 2] != t0[11 +: 2]); else y2 <= b; end
endmodule
