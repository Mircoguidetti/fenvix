module t #(parameter L=16, B=512)(input clk, rst, input v, input [L-1:0][4:0] len, input [L-1:0][15:0] d, output logic ov, output logic [B-1:0] o, output logic [$clog2(B)-1:0] fill);
 logic [2*B-1:0] acc, n; logic [$clog2(2*B)-1:0] p; logic [$clog2(B):0] f;
 always_comb begin n = acc; p = 11'(fill); if (v) for (int i=0;i<L;i++) begin n |= (2*B)'(d[i] & ~(16'hffff << len[i])) << p; p = p + len[i]; end end
 always_ff @(posedge clk) if (rst) begin acc<='0; fill<='0; ov<=0; end else begin ov <= p>=B; if (p>=B) begin o <= n[B-1:0]; acc <= n>>B; fill <= p-B; end else begin acc<=n; fill<=p; end end
endmodule
