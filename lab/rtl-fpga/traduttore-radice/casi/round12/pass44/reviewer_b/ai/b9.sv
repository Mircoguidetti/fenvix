module b9 #(parameter N=16)(input clk, rst, req, we, input [$clog2(N)-1:0] s, input [19:0] t, output logic hit, output logic [1:0] way, output logic [19:0] ev);
 logic [N-1:0][3:0][19:0] tg; logic [N-1:0][3:0] v; logic [N-1:0][3:0][3:0] lru; logic [3:0] m; logic [1:0] vic;
 always_comb begin hit=0; way=0; for (int w=0;w<4;w++) begin m[w]=v[s][w]&&tg[s][w]==t; if (m[w]) begin hit=1; way=2'(w); end end vic=0; for (int w=3;w>=0;w--) if (lru[s][w]=='0) vic=2'(w); for (int w=0;w<4;w++) if (!v[s][w]) vic=2'(w); ev=tg[s][vic]; end
 always_ff @(posedge clk) if (rst) begin v<='0; lru<='0; end else if (req) begin automatic logic [1:0] u = hit ? way : vic; if (!hit && we) begin tg[s][u]<=t; v[s][u]<=1; end for (int w=0;w<4;w++) begin lru[s][u][w] <= w!=32'(u); if (w!=32'(u)) lru[s][w][u] <= 0; end end
endmodule
