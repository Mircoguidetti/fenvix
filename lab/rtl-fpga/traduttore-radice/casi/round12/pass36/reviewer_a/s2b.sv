module s2 #(parameter P=128,W=64)(input logic clk, rst_n, input logic [P-1:0][W-1:0] d, input logic [P-1:0][$clog2(P)-1:0] s, input logic [P-1:0] v, output logic [P-1:0][W-1:0] q, output logic [P-1:0] qv, input logic [P-1:0] rdy);
 logic [P-1:0][P-1:0] rq, g, mk; logic [P-1:0][W-1:0] x;
 always_comb for (int o=0;o<P;o++) for (int i=0;i<P;i++) rq[o][i]=v[i]&&s[i]==o;
 for (genvar o=0;o<P;o++) begin : a logic [P-1:0] m; assign m = rq[o]&mk[o]; assign g[o] = |m ? m & -m : rq[o] & -rq[o]; always_comb begin x[o]='0; for (int i=0;i<P;i++) x[o] |= {W{g[o][i]}} & d[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin mk[o]<='1; qv[o]<=0; q[o]<='0; end else if (rdy[o]||!qv[o]) begin qv[o]<=|rq[o]; q[o]<=x[o]; if (|rq[o]) mk[o]<=~((g[o]-1)|g[o]); end end
endmodule
