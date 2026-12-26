module r48s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r48(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6680; localparam logic [12:0] L = 13'd4968;
  wire [12:0] t0 = 13'd662; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r48s u(13'd7210, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[a[3:0]] >= P[12 +: 1]) < {2{a[2]}});
  always_ff @(posedge clk) begin y0 <= (((P[a[3:0]] & P[11+6:11]) && (t0[0] - a[12+2:12])) || ((a >= k0) >= (t1[11+6:11] & S.f[k0 +: 3]))); if (({2{P[12+1:12]}} < (a[k0 +: 7] << 2))) y1 <= (k1 != t0); else y1 <= b; case ((L[14 +: 3] != t0[13 +: 1])) (S.f[k1] == S.f[k1]): y2 <= a; (S.f[k0 +: 1] < P[7+6:7]): y2 <= ~a; default: y2 <= (~&b); endcase end
endmodule
