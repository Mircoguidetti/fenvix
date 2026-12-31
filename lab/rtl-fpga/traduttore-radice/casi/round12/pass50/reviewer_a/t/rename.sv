module t #(parameter W=8,A=32,P=128)(input clk, rst, input [W-1:0] v, input [W-1:0][4:0] rd, r1, r2, input [W-1:0][6:0] fp, output logic [W-1:0][6:0] p1, p2, old, input ck, rb, input [1:0] ci);
 logic [A-1:0][6:0] map, n; logic [3:0][A-1:0][6:0] snap; logic [P-1:0] busy;
 always_comb begin n=map; for (int i=0;i<W;i++) begin p1[i]=n[r1[i]]; p2[i]=n[r2[i]]; old[i]=n[rd[i]]; if (v[i] && rd[i]!=0) n[rd[i]]=fp[i]; end end
 always_ff @(posedge clk) if (rst) begin for (int i=0;i<A;i++) map[i]<=7'(i); busy<='0; end else begin map <= rb ? snap[ci] : n; if (ck) snap[ci]<=n; for (int i=0;i<W;i++) if (v[i]) busy[fp[i]]<=1; end endmodule
