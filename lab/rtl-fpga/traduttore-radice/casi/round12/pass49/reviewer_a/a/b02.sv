//TOP t
// FP16 adder/multiplier with leading zero count and rounding
module t(input clk, input [15:0] a, b, input op, output logic [15:0] y, output logic [4:0] fl);
 function automatic logic [3:0] lzc(input logic [13:0] x); lzc = 14; for (int i = 13; i >= 0; i--) if (x[i]) begin lzc = 4'(13 - i); break; end endfunction
 logic sa, sb, sl, ss; logic [4:0] ea, eb, el, es; logic [10:0] ma, mb, ml, ms; logic [13:0] al, sh; logic [14:0] sum; logic [21:0] pr; logic [3:0] lz; logic sticky; logic signed [6:0] e; logic [10:0] r; logic [15:0] z;
 always_comb begin {sa, ea, ma[9:0]} = a; {sb, eb, mb[9:0]} = b; ma[10] = |ea; mb[10] = |eb;
  if ({ea,ma} >= {eb,mb}) {sl,el,ml,ss,es,ms} = {sa,ea,ma,sb,eb,mb}; else {sl,el,ml,ss,es,ms} = {sb,eb,mb,sa,ea,ma};
  sh = {ms, 3'b0} >> (el - es); sticky = |({ms, 3'b0} & ((14'd1 << (el - es)) - 1)); al = {ml, 3'b0}; pr = ma * mb; z = '0; e = 0; lz = 0; r = 0; sum = '0;
  if (!op) begin sum = sl ^ ss ? al - {sh[13:1], sh[0] | sticky} : al + {sh[13:1], sh[0] | sticky};
   if (sum[14]) begin e = $signed({2'b0, el}) + 1; sum = {1'b0, sum[14:2], |sum[1:0]}; end else begin lz = lzc(sum[13:0]); e = $signed({2'b0, el}) - $signed({3'b0, lz}); sum[13:0] = sum[13:0] << lz; end
   r = {1'b0, sum[12:3]} + (sum[2] & (|sum[1:0] | sum[3])); z = {sl, e[4:0] + {4'b0, r[10]}, r[9:0]}; if (sum == 0 || e <= 0) z = '0; end
  else begin e = $signed({2'b0, ea}) + $signed({2'b0, eb}) - 7'sd15; if (pr[21]) begin e++; r = {1'b0, pr[20:11]} + pr[10]; end else r = {1'b0, pr[19:10]} + pr[9]; z = e <= 0 ? {sa ^ sb, 15'b0} : e >= 31 ? {sa ^ sb, 5'h1f, 10'b0} : {sa ^ sb, e[4:0] + 5'(r[10]), r[9:0]}; end end
 always_ff @(posedge clk) begin y <= z; fl <= {sticky, z == 0, e[2:0]}; end
endmodule
