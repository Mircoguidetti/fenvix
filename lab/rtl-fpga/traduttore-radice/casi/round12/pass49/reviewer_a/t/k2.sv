//TOP t
module t(input clk, input [1023:0] m, input [511:0] h, output logic [511:0] q);
 function automatic [31:0] rr(input [31:0] x, input int n); return (x >> n) | (x << (32-n)); endfunction
 logic [31:0] w [64]; logic [31:0] s [8], t1, t2; always_comb begin for (int i=0;i<16;i++) w[i] = m[32*i +: 32]; for (int i=16;i<64;i++) w[i] = (rr(w[i-2],17)^rr(w[i-2],19)^(w[i-2]>>10)) + w[i-7] + (rr(w[i-15],7)^rr(w[i-15],18)^(w[i-15]>>3)) + w[i-16];
 for (int i=0;i<8;i++) s[i] = h[32*i +: 32]; for (int i=0;i<64;i++) begin t1 = s[7] + (rr(s[4],6)^rr(s[4],11)^rr(s[4],25)) + ((s[4]&s[5])^(~s[4]&s[6])) + 32'h428a2f98 + i + w[i]; t2 = (rr(s[0],2)^rr(s[0],13)^rr(s[0],22)) + ((s[0]&s[1])^(s[0]&s[2])^(s[1]&s[2])); for (int j=7;j>0;j--) s[j] = s[j-1]; s[4] = s[4] + t1; s[0] = t1 + t2; end end
 always_ff @(posedge clk) for (int i=0;i<8;i++) q[32*i +: 32] <= h[32*i +: 32] + s[i]; endmodule
