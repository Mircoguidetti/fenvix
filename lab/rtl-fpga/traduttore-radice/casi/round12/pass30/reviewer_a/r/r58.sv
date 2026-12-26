module r58s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r58(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5711; localparam logic [12:0] L = 13'd7971;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r58s u(13'd5899, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[a[3:0]] | 1'b1) >= (P[a[3:0]] >= b[1]));
  always_ff @(posedge clk) begin case ((~&b)) (L[a[3:0]] == a[11 +: 7]): y0 <= a; (t0[k0 +: 2] & P[12 +: 2]): y0 <= ~a; default: y0 <= (L[k0 +: 1] | b[1]); endcase y1 <= {(P[14+1:14] ^ b), (P == b)}; if (((L[13+6:13] + P[12 +: 3]) << 2)) y2 <= (L[a[3:0]] < S.f[k0 +: 1]); else y2 <= b; end
endmodule
