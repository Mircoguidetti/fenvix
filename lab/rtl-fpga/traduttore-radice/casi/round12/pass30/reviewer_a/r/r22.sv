module r22s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r22(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd23; localparam logic [4:0] L = 5'd14;
  wire [4:0] t0 = 5'd31; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r22s u(5'd15, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ($signed(t1[k0 +: 1]) && (P[k1] | k0));
  always_ff @(posedge clk) begin case ((t0[6 +: 2] - L[3 +: 2])) (a[k0 +: 2] || t1): y0 <= a; (&t0[3 +: 2]): y0 <= ~a; default: y0 <= (L[k1] - P[k1]); endcase y1 <= fu((t0[a[3:0]] == a[2]), (t0[0] && a[k1])); y2 <= (((t1 < k1) ? (a[4+1:4] - S.f[3+2:3]) : (&P[k1])) << k1[1:0]); end
endmodule
