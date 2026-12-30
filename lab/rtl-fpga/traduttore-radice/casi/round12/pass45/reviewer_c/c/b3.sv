// top b3_cp
// top b3_sb
// top b3_ck
// top b3_perf
// top b3_scan
package b3_p; typedef enum logic [3:0] {NOPE=0,LD=1,ST=2,MM=4,VA=5,VM=6,BAR=8,HLT=15} op_e;
 typedef union packed { logic [31:0] w; struct packed {op_e op; logic [3:0] d; logic [23:0] imm;} i; struct packed {op_e op; logic [3:0] d,a,b; logic [15:0] im;} r; } in_t;
 typedef struct packed {logic wr,rd1,rd2,bar,ill; logic [1:0] u;} dc_t;
 localparam dc_t DT [16] = '{0:'0, 1:'{1,0,0,0,0,2'd0}, 2:'{0,1,0,0,0,2'd0}, 4:'{1,1,1,0,0,2'd1}, 5:'{1,1,1,0,0,2'd2}, 6:'{wr:1,rd1:1,rd2:1,u:2'd2,default:0}, 8:'{bar:1'b1,default:'0}, 15:'{default:'0}, default:'{ill:1'b1,default:'0}};
endpackage
module b3_cp import b3_p::*;(input logic clk,rst_n, input in_t ins, input logic iv, output logic ir, output dc_t dc, output logic [3:0] iss, input logic [3:0] dn, output logic hlt, output logic [15:0] busy);
 dc_t c; assign c=DT[ins.i.op]; logic [2:0] fl [4]; logic hz;
 always_comb begin hz=0; if (c.wr) hz|=busy[ins.r.d]; if (c.rd1) hz|=busy[ins.r.a]; if (c.rd2) hz|=busy[ins.r.b]; if (c.bar) foreach (fl[i]) hz|=|fl[i]; end
 assign ir=~hz&~hlt; wire go=iv&ir;
 always_comb begin iss='0; if (go && ins.i.op inside {LD,ST,[MM:VM]}) iss[c.u]=1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin dc<='0; hlt<=0; fl<='{default:0}; end else begin if (go) dc<=c; if (go&&ins.i.op==HLT) hlt<=1; for (int i=0;i<4;i++) fl[i]<=fl[i]+3'(iss[i])-3'(dn[i]&&fl[i]!=0); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) busy<='0; else begin if (dn[1]) busy[ins.r.b]<=0; if (go&c.wr) busy[ins.r.d]<=1; end
endmodule
module b3_sb #(parameter N=32)(input logic clk,rst_n, input logic [1:0] sv, input logic [1:0][4:0] sr, input logic [2:0] cv, input logic [2:0][4:0] cr, input logic [3:0][4:0] q, output logic [3:0] rdy, output logic [5:0] n);
 bit [N-1:0] b, nb; always_comb begin nb=b; for (int i=0;i<3;i++) if (cv[i]) nb &= ~(N'(1)<<cr[i]); for (int i=0;i<2;i++) nb |= N'(sv[i])<<sr[i]; nb[0]=0; foreach (rdy[i]) rdy[i]=~b[q[i]] | (cv[0]&&cr[0]==q[i]); n=6'($countones(b)); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) b<='0; else b<=nb;
endmodule
module b3_icg(input logic ck,en,te, output logic g); logic l; always_latch if (!ck) l<=en|te; assign g=ck&l; endmodule
module b3_ck(input logic clk,rst_n,te, input logic [2:0] en, input logic [7:0] d, output logic [7:0] a,b,c, output logic [3:0] dv);
 logic [2:0] g; logic r1,r2; wire rs=te?rst_n:r2;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2,r1}<='0; else {r2,r1}<={r1,1'b1};
 b3_icg i [2:0] (.ck(clk),.en(en),.te(te),.g(g));
 always_ff @(posedge g[0] or negedge rs) if (!rs) a<=0; else a<=d; always_ff @(posedge g[1] or negedge rs) if (!rs) b<=0; else b<=a+b; always_ff @(posedge g[2]) c<=b^d;
 always_ff @(posedge clk or negedge rs) if (!rs) dv<=4'b0001; else dv<={dv[2:0],dv[3]};
endmodule
module b3_perf #(parameter N=5,W=20)(input logic clk,rst_n, input logic [N-1:0] ev, input logic [N-1:0][2:0] inc, input logic snap,clr, input logic [2:0] sel, output logic [W-1:0] rd, output logic [N-1:0] ov);
 logic [W-1:0] c [N], s [N]; for (genvar i=0;i<N;i++) begin : k logic [W:0] t; assign t={1'b0,c[i]}+(ev[i]?inc[i]:'0);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c[i]<='0; s[i]<='0; ov[i]<=0; end else begin c[i]<=clr?'0:t[W]?'1:t[W-1:0]; if (snap) s[i]<=c[i]; ov[i]<=(ov[i]|t[W])&~clr; end end
 always_comb rd = sel<N ? s[sel] : W'({<<4{s[0]}});
endmodule
module b3_scan #(parameter L=12)(input clk,rst_n,se,si,te, input [L-1:0] d, output so, output reg [L-1:0] q, output reg [15:0] misr);
 wire [L:0] ch; assign ch[0]=si; assign so=ch[L]; genvar i; generate for (i=0;i<L;i=i+1) begin:f wire m; assign m=se?ch[i]:d[i]; always @(posedge clk or negedge rst_n) if (!rst_n) q[i]<=1'b0; else q[i]<=m; assign ch[i+1]=q[i]; end endgenerate
 integer j; always @(posedge clk) if (!rst_n) misr<=16'hffff; else if (te) begin for (j=0;j<16;j=j+1) misr[j] <= (j==0?misr[15]:misr[j-1]) ^ (j<L ? q[j%L] : 1'b0) ^ (misr[15] & (16'h1021>>j)); end
endmodule
