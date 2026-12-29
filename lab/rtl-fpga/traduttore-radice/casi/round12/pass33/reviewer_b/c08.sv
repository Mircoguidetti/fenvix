module t(input c1, c2, r, input [7:0] d, input w, output reg [7:0] a, b, output reg [3:0] g1, g2, output [7:0] y, output reg t2);
  reg [7:0] m [0:7]; reg [2:0] wp, rp; reg t1, s1, s2, s3; always @(posedge c1 or posedge r) if (r) begin wp <= 0; t1 <= 0; end else if (w) begin m[wp] <= d; wp <= wp + 1; if (wp == 7) t1 <= ~t1; end
  always @(posedge c2 or posedge r) if (r) {s3, s2, s1, rp, t2} <= 0; else begin {s3, s2, s1} <= {s2, s1, t1}; if (s3 ^ s2) rp <= 0; else if (rp != 7) rp <= rp + 1; t2 <= s3 ^ s2; a <= m[rp]; end
  always @(negedge c1) b <= a; always @(posedge c1) g1 <= g1 + (d > a); always @(posedge c2) g2 <= {g2[2:0], c1}; assign y = c1 ? a : b;
endmodule
