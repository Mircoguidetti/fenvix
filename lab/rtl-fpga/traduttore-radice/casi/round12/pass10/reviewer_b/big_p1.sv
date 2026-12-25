module p1(input clk, input [511:0] d, input [5:0] off, len, input v, output logic [511:0] q, output logic [63:0] k, output logic ov);
 logic [511:0] b; logic [6:0] c; logic [1023:0] w; logic [63:0] m; always_comb begin for (int i=0;i<64;i++) m[i] = 6'(i)<=len; w = {512'd0,b}; for (int i=0;i<64;i++) if (m[i] && v) w[(c+i)*8 +: 8] = d[((i+off)%64)*8 +: 8]; end
 always_ff @(posedge clk) begin ov<=0; if (v) begin if (c+len+1>=64) begin q<=w[511:0]; ov<=1; b<=w[1023:512]; c<=c+len+1-64; end else begin b<=w[511:0]; c<=c+len+1; end end for (int i=0;i<64;i++) k[i]<=m[i]; end endmodule
