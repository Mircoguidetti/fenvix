// lru matrix + tag CAM 64 ways + tree plru 64
module t04_256 #(parameter N=256)(input logic clk, rst, input logic acc, input logic [19:0] tag, output logic hit, output logic [$clog2(N)-1:0] way, vic);
 logic [19:0] t [N]; logic [N-1:0] v; logic [N-1:0][N-1:0] m; logic [N-1:0] h; logic [$clog2(N)-1:0] w;
 always_comb begin hit=0; way=0; for (int i=0;i<N;i++) begin h[i] = v[i] && t[i]==tag; if (h[i]) begin hit=1; way=($clog2(N))'(i); end end vic=0; for (int i=N-1;i>=0;i--) if (m[i]==0) vic=($clog2(N))'(i); w = hit ? way : vic; end
 always_ff @(posedge clk) if (rst) begin v<='0; m<='0; end else if (acc) begin if (!hit) begin t[vic] <= tag; v[vic] <= 1; end for (int i=0;i<N;i++) begin m[w][i] <= 1; end for (int i=0;i<N;i++) m[i][w] <= 0; end endmodule
