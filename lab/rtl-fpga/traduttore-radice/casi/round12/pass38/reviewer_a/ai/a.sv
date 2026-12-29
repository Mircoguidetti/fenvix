// 1: MAC array with instances, signed*unsigned, saturation, rounding
module pe #(parameter int W=8, parameter int ID=0)(input logic clk, rst_n, en, input logic signed [W-1:0] a, input logic [W-1:0] w, input logic signed [23:0] ps, output logic signed [W-1:0] ao, output logic signed [23:0] pso);
 logic signed [2*W:0] p; assign p = a * $signed({1'b0,w});
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ao<='0; pso<='0; end else if(en) begin ao<=a; pso<=ps+24'(p)+24'(signed'(ID)); end
endmodule
module sa(input logic clk, rst_n, en, input logic [3:0][7:0] a, input logic [3:0][3:0][7:0] w, input logic [1:0] sh, output logic [3:0][7:0] q);
 logic signed [7:0] h [0:3][0:4]; logic signed [23:0] v [0:4][0:3];
 for(genvar r=0;r<4;r++) begin:g assign h[r][0]=a[r]; for(genvar c=0;c<4;c++) begin:k pe #(8,r-c) u(.clk,.rst_n,.en,.a(h[r][c]),.w(w[r][c]),.ps(v[r][c]),.ao(h[r][c+1]),.pso(v[r+1][c])); end end
 for(genvar c=0;c<4;c++) begin:o assign v[0][c]='0; logic signed [23:0] rn; always_comb begin rn = (v[4][c] + (24'sd1 <<< (sh+3))) >>> (sh+4); q[c] = rn>127?8'sd127: rn < -128 ? -8'sd128 : rn[7:0]; end end
endmodule
// 2: float add by hand
module fadd(input logic clk, input logic [15:0] a,b, output logic [15:0] y);
 logic [4:0] ea,eb,e; logic [10:0] ma,mb; logic sa,sb,s; logic [13:0] x,z; logic [14:0] m; logic [3:0] lz; logic [4:0] d;
 always_comb begin
  if (a[14:0]>=b[14:0]) begin {sa,ea}=a[15:10]; ma={|a[14:10],a[9:0]}; {sb,eb}=b[15:10]; mb={|b[14:10],b[9:0]}; end
  else begin {sa,ea}=b[15:10]; ma={|b[14:10],b[9:0]}; {sb,eb}=a[15:10]; mb={|a[14:10],a[9:0]}; end
  d=ea-eb; x={ma,3'b0}; z={mb,3'b0}>>d; z[0]=z[0] | |({mb,3'b0} & ((14'd1<<d)-14'd1));
  m = sa==sb ? x+z : x-z; s=sa; lz=0; for(int i=0;i<=14;i++) if(m[i]) lz=4'(14-i);
  if(m=='0) begin e=0; m=0; end else if (m[14]) begin m = {1'b0,m[14:2],m[1]|m[0]}; e=ea+1; end else if (ea > lz-1) begin m = m << (lz-1); e = ea-(lz-1); end else begin m = m << (ea==0?0:ea-1); e=0; end
 end
 always_ff @(posedge clk) y <= {s, e, 10'(m[12:3] + (m[2]&(m[3]|m[1]|m[0])))};
endmodule
// 3: ping pong buffer with byte enables and registered output
module pingpong(input logic clk, input logic we, input logic [3:0] be, input logic [4:0] wa, ra, input logic [31:0] d, input logic swap, re, output logic [31:0] q);
 logic [31:0] m0 [32], m1[32]; logic bank; initial bank=0;
 always_ff @(posedge clk) begin if(swap) bank<=~bank; for(int i=0;i<4;i++) if(we&&be[i]) begin if(bank) m1[wa][8*i+:8]<=d[8*i+:8]; else m0[wa][8*i+:8]<=d[8*i+:8]; end if(re) q<= bank? m0[ra]:m1[ra]; end
endmodule
// 4: async fifo two clocks with gray pointers
module afifo(input logic wclk, rclk, wrst_n, rrst_n, w, r, input logic [7:0] d, output logic [7:0] q, output logic full, empty);
 logic [7:0] m[8]; logic [3:0] wb,rb,wg,rg,w1,w2,r1,r2; wire [3:0] wn=wb+4'(w&!full), rn=rb+4'(r&!empty);
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) {wb,wg,r1,r2}<='0; else begin wb<=wn; wg<=wn^(wn>>1); {r2,r1}<={r1,rg}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) {rb,rg,w1,w2}<='0; else begin rb<=rn; rg<=rn^(rn>>1); {w2,w1}<={w1,wg}; end
 always_ff @(posedge wclk) if(w&!full) m[wb[2:0]]<=d; assign q=m[rb[2:0]]; assign full = wg=={~r2[3:2],r2[1:0]}; assign empty= rg==w2;
endmodule
// 5: clock gate with latch and scan
module cgl(input logic clk, en, te, input logic [7:0] d, si, input logic se, output logic [7:0] q, output logic gck);
 logic l; always_latch if(!clk) l = en|te; assign gck = clk & l; always_ff @(posedge gck) q <= se ? {q[6:0], si[0]} : q + d;
endmodule
// 6: round robin arbiter + credits
module rr(input logic clk, rst, input logic [7:0] req, input logic ret, output logic [7:0] gnt, output logic [2:0] cr);
 logic [7:0] mask; wire [7:0] mr=req&mask; wire [7:0] pick = |mr ? mr & (~mr+1) : req & (~req+1);
 assign gnt = cr!=0 ? pick : '0;
 always_ff @(posedge clk) if(rst) begin mask<='1; cr<=3'd4; end else begin if(|gnt) mask <= ~((gnt-1)|gnt); cr <= cr - 3'(|gnt) + 3'(ret && cr!=3'd4); end
endmodule
// 7: wide dot product 1024 bits
module dot(input logic clk, input logic [1023:0] a, input logic [1023:0] b, input logic sg, output logic signed [31:0] y);
 logic signed [31:0] s; always_comb begin s='0; for(int i=0;i<32;i++) s += sg ? 32'($signed(a[i*32+:8])*$signed(b[i*32+:8])) : 32'(a[i*32+:8]*b[i*32+:8]); end always_ff @(posedge clk) y<=s;
endmodule
// 8: interface + modport + struct through ports
package pk; typedef struct packed { logic [1:0] op; logic [3:0] id; logic [15:0] dat; } req_t; function automatic logic [15:0] mix(req_t r); return r.op==2 ? {r.dat[7:0],r.dat[15:8]} : r.op==1 ? ~r.dat : r.dat + 16'(r.id); endfunction endpackage
interface vr(input logic clk); logic v,r; pk::req_t d; modport s(output v,d,input r,clk); modport k(input v,d,clk,output r); endinterface
module skid(vr.k i, vr.s o); pk::req_t b; logic bv; initial bv=0; assign i.r=!bv; assign o.v=i.v|bv; assign o.d=bv?b:i.d; always_ff @(posedge i.clk) if(!o.r) begin if(i.v&&!bv) begin b<=i.d; bv<=1; end end else bv<=0; endmodule
module ift(input logic clk, input logic v, input pk::req_t d, input logic r, output logic rdy, ov, output logic [15:0] y); vr a(clk), b(clk), c(clk); assign a.v=v; assign a.d=d; assign rdy=a.r; skid s0(a,b); skid s1(b,c); assign c.r=r; assign ov=c.v; assign y=pk::mix(c.d); endmodule
// 9: ring noc 4 nodes
module rn(input logic clk, input logic [3:0][9:0] in, output logic [3:0][9:0] out); logic [3:0][9:0] s; always_ff @(posedge clk) for(int i=0;i<4;i++) s[i] <= s[(i+3)%4][9] && s[(i+3)%4][8:7] != 2'(i) ? s[(i+3)%4] : in[i]; always_comb for(int i=0;i<4;i++) out[i] = s[(i+3)%4][8:7]==2'(i) ? s[(i+3)%4] : '0; endmodule
