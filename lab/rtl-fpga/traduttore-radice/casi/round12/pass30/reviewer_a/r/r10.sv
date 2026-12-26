module r10s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r10(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4362; localparam logic [12:0] L = 13'd5448;
  wire [12:0] t0 = 13'd1294; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r10s u(13'd793, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({2{t0[k0 +: 2]}} | (t0[a[3:0]] ^ P[13+6:13]));
  always_ff @(posedge clk) begin y0 <= fu($signed(P[a[3:0]]), (L[a[3:0]] << k1[1:0])); if ((!(t0[k0 +: 7] & P[14+1:14]))) y1 <= (k0 | S.f[k1]); else y1 <= b; y2 <= $signed((P[k1] == P[14+0:14])); end
endmodule
