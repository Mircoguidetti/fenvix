module n1 #(parameter int unsigned NL=3)(input logic [7:0] a, output logic [7:0] s, output logic [7:0] t);
 for (genvar level = 0; unsigned'(level) < NL; level++) begin : g
  for (genvar k = 0; k < 2**level; k++) begin : gl
    assign s[2**level-1+k] = a[k] ^ a[level];
  end
 end
 assign s[7] = 0;
 always_comb begin for (int unsigned i=0;i<8;i++) t[i] = a[7-i]; end
endmodule
module n2 #(parameter int unsigned W=8)(input logic [W-1:0] a, output logic [W-1:0] t);
 always_comb begin for (int unsigned i=0;i<W;i++) t[i] = a[W-1-i]; end
endmodule
module n3 #(parameter int unsigned W=6)(input logic [W-1:0] a, output logic [W-1:0] t, output logic [W-1:0][2:0] l);
 always_comb begin for (int unsigned i=0;i<W;i++) t[i] = a[W-1-i]; end
 for (genvar j = 0; unsigned'(j) < W; j++) begin : g_l assign l[j] = (3)'(unsigned'(j)); end
endmodule
module n4 #(parameter int unsigned W=6)(input logic [W-1:0] a, output logic [W-1:0] t);
 for (genvar j = 0; j < W; j++) begin : g_l assign t[j] = a[(j+1)%W]; end
endmodule
