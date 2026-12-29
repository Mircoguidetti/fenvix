module t(input logic clk, input logic [15:0] a, b, output logic [15:0] y);
 logic sa, sb; logic [4:0] ea, eb, d; logic [10:0] ma, mb; logic [15:0] x, z; logic [14:0] m1, m2; logic [15:0] s; logic [4:0] lz; logic [5:0] e;
 always_comb begin {x,z} = a[14:0] >= b[14:0] ? {a,b} : {b,a}; {sa,ea} = x[15:10]; {sb,eb} = z[15:10]; ma = {|ea, x[9:0]}; mb = {|eb, z[9:0]}; d = ea - eb; m1 = {1'b0,ma,3'b0}; m2 = {1'b0,mb,3'b0}; if (d > 13) m2 = |m2; else begin automatic logic st = |(m2 & ~({15{1'b1}} << d)); m2 = m2 >> d; m2[0] |= st; end
 s = sa ^ sb ? m1 - m2 : m1 + m2; lz = 0; for (int i=0;i<=14;i++) if (s[i]) lz = 14 - i; e = ea; if (s == 0) begin y_ = 0; end else begin if (s[14]) begin s = {1'b0, s[15:2], s[1]|s[0]}; e++; end else begin if (lz - 1 >= e) begin s <<= e; e = 0; end else begin s <<= lz-1; e -= lz-1; end end if (s[2] && (s[3] || |s[1:0])) s += 8; y_ = {sa, e[4:0], s[12:3]}; end end
 logic [15:0] y_; always_ff @(posedge clk) y <= y_;
endmodule
