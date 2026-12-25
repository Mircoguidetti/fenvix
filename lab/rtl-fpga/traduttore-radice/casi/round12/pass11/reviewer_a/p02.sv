module p02(input clk, input [31:0] a, b, input sub, output logic [31:0] y);
 logic s, sa, sb; logic [7:0] ea, eb, e; logic [26:0] ma, mb; logic [27:0] m; logic [4:0] lz; logic st;
 always_comb begin sa = a[31]; sb = b[31] ^ sub; ea = a[30:23]; eb = b[30:23]; ma = {|ea, a[22:0], 3'b0}; mb = {|eb, b[22:0], 3'b0};
  if ({eb, mb} > {ea, ma}) begin {sa, sb} = {sb, sa}; {ea, eb} = {eb, ea}; {ma, mb} = {mb, ma}; end
  st = 0; for (int i = 0; i < 27; i++) if (i < ea - eb) st |= mb[i]; mb = (ea - eb > 26) ? 27'(|mb) : (mb >> (ea - eb)); mb[0] |= st;
  m = sa == sb ? ma + mb : ma - mb; s = sa; e = ea; lz = 0;
  if (m[27]) begin m = {1'b0, m[27:2], m[1] | m[0]}; e++; end else begin for (int i = 26; i >= 0; i--) begin if (m[i]) break; lz++; end if (lz < e) begin m <<= lz; e -= 8'(lz); end else e = 0; end
  if (m[2] && (m[1] | m[0] | m[3])) m += 8; if (m[27]) begin m >>= 1; e++; end y = m == 0 ? 0 : {s, e, m[25:3]}; end
endmodule
