module r31s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r31(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd31; localparam logic [4:0] L = 5'd26;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r31s u(5'd14, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((~&t1[a[3:0]]) == (a[k0 +: 1] != t1));
  always_ff @(posedge clk) begin case ((t0[4+2:4] ? P[a[3:0]] : a[a[3:0]])) (L[k1] != b): y0 <= a; (S.f[3+0:3] >= P[6 +: 2]): y0 <= ~a; default: y0 <= (!t0[0]); endcase y1 <= fu((b[1] ? k0 : S.f[6+6:6]), (S.f[k1] || t1[a[3:0]])); y2 <= fu((P[k1] == t0[k0 +: 3]), (a[2] ^ P[k1])); end
endmodule
