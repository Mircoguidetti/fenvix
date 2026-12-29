interface st_if #(parameter W=16) (input logic clk); logic v,r; logic [W-1:0] d; logic [1:0] dst; modport src(output v,d,dst, input r); modport snk(input v,d,dst, output r); endinterface
module rr_arb #(parameter N=4)(input logic clk,rst, input logic [N-1:0] req, input logic ack, output logic [N-1:0] gnt);
 logic [N-1:0] mask, m, u; assign m=req&mask; assign u = |m ? m & (~m+1) : req & (~req+1); assign gnt=u;
 always_ff @(posedge clk) if (rst) mask<='1; else if (ack && |u) mask <= ~((u-1)|u);
endmodule
module xbar(input logic clk,rst, input logic [3:0] iv, input logic [3:0][15:0] id, input logic [3:0][1:0] idst, output logic [3:0] ir, output logic [3:0] ov, output logic [3:0][15:0] od, input logic [3:0] orr);
 st_if s[4](clk); logic [3:0] g [4]; logic [3:0] rq [4];
 logic [3:0] sv; logic [3:0][15:0] sd; logic [3:0][1:0] sdst;
 for (genvar i=0;i<4;i++) begin assign s[i].v=iv[i]; assign s[i].d=id[i]; assign s[i].dst=idst[i]; assign ir[i]=s[i].r; assign sv[i]=s[i].v; assign sd[i]=s[i].d; assign sdst[i]=s[i].dst; assign s[i].r = g[0][i]&orr[0] | g[1][i]&orr[1] | g[2][i]&orr[2]|g[3][i]&orr[3]; end
 for (genvar o=0;o<4;o++) begin for (genvar i=0;i<4;i++) assign rq[o][i]=sv[i]&&sdst[i]==o; rr_arb a(.clk,.rst,.req(rq[o]),.ack(orr[o]),.gnt(g[o]));
  always_comb begin ov[o]=|g[o]; od[o]='0; for (int i=0;i<4;i++) od[o] |= {16{g[o][i]}} & sd[i]; end end
endmodule
