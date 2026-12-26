module r55s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r55(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd31; localparam logic [4:0] L = 5'd23;
  wire [4:0] t0 = 5'd30; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r55s u(5'd0, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[k1] ? a[2] : 1'b1) ? (S.f[k0 +: 3] & P[4 +: 3]) : (~&L[k0 +: 3]));
  always_ff @(posedge clk) begin if ({(S.f[6+1:6] != a[a[3:0]]), (a[a[3:0]] ? S.f[k0 +: 2] : t0)}) y0 <= (|t1[a[3:0]]); else y0 <= b; if ($signed((P[a[3:0]] && L[5+1:5]))) y1 <= (t1[k1] && t0[6 +: 2]); else y1 <= b; if ((!(k0 ? S.f[4+6:4] : a[a[3:0]]))) y2 <= (a[k1] + k1); else y2 <= b; end
endmodule
