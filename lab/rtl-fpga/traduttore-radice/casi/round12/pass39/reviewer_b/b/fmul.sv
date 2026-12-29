module t(input logic clk, input logic v, input logic [15:0] a, b, output logic [15:0] y, output logic vo);
 // bfloat16-like adder, 2 stages
 logic sa, sb; logic [7:0] ea, eb; logic [7:0] ma, mb; logic s1, sub1, v1; logic [7:0] e1; logic [11:0] m1, m2;
 wire swap = b[14:0] > a[14:0]; wire [15:0] hi = swap ? b : a, lo = swap ? a : b; wire [7:0] d = hi[14:7]-lo[14:7];
 wire [10:0] mh = {|hi[14:7], hi[6:0], 3'b0}, ml0 = {|lo[14:7], lo[6:0], 3'b0}; wire [10:0] ml = d > 10 ? 11'd0 : ml0 >> d; wire st = |(ml0 & ~({11{1'b1}} << (d>10?10:d)));
 always_ff @(posedge clk) begin v1<=v; s1 <= hi[15]; sub1 <= hi[15]^lo[15]; e1 <= hi[14:7]; m1 <= (hi[15]^lo[15]) ? {1'b0,mh}-{1'b0,ml|11'(st)} : {1'b0,mh}+{1'b0,ml|11'(st)}; end
 logic [3:0] lz; always_comb begin lz = 12; for (int i=0;i<12;i++) if (m1[i]) lz = 4'(11-i); end
 wire [11:0] n = m1 << lz; wire signed [9:0] e2 = $signed({2'b0,e1}) + 10'sd1 - $signed({6'b0,lz}); wire rnd = n[3] & (|n[2:0] | n[4]); wire [8:0] mr = {1'b0,n[11:4]} + 9'(rnd);
 always_ff @(posedge clk) begin vo<=v1; if (m1==0 || e2 <= 0) y <= {s1&(m1!=0),15'b0}; else if (e2 + mr[8] >= 255) y <= {s1,8'hff,7'h0}; else y <= {s1, 8'(e2+mr[8]), mr[8]?mr[7:1]:mr[6:0]}; end
endmodule
