interface axil_if #(parameter AW=8, DW=32)(input logic clk, rst_n);
 logic awv,awr,wv,wr,bv,br,arv,arr,rv,rr; logic [AW-1:0] awa, ara; logic [DW-1:0] wd, rd; logic [DW/8-1:0] ws; logic [1:0] bresp, rresp;
 modport s(input clk,rst_n,awv,wv,br,arv,rr,awa,ara,wd,ws, output awr,wr,bv,arr,rv,rd,bresp,rresp);
 modport m(output awv,wv,br,arv,rr,awa,ara,wd,ws, input clk,rst_n,awr,wr,bv,arr,rv,rd,bresp,rresp);
endinterface
module regs(axil_if.s b, output logic [31:0] ctrl, output logic pulse);
 typedef enum logic [1:0] {OKAY=0, SLVERR=2, DECERR=3} resp_e; logic [3:0][7:0] r [5]; logic ah, dh; logic [7:0] a_q; logic [31:0] d_q; logic [3:0] s_q;
 assign b.awr = !ah, b.wr = !dh, b.arr = !b.rv || b.rr; wire go = ah && dh && (!b.bv || b.br); wire [5:0] wi = a_q[7:2];
 always_ff @(posedge b.clk or negedge b.rst_n) if (!b.rst_n) begin ah<=0; dh<=0; b.bv<=0; b.rv<=0; b.bresp<=OKAY; b.rresp<=OKAY; b.rd<='0; pulse<=0; foreach (r[i]) r[i] <= 32'h1000*i; end else begin pulse <= 0;
  if (b.awv && b.awr) begin ah<=1; a_q<=b.awa; end if (b.wv && b.wr) begin dh<=1; {s_q,d_q}<={b.ws,b.wd}; end if (b.bv && b.br) b.bv<=0;
  if (go) begin ah<=0; dh<=0; b.bv<=1; b.bresp <= OKAY; unique case (wi) inside [0:4]: for (int k=0;k<4;k++) if (s_q[k]) r[wi][k] <= d_q[k*8+:8]; 6'h3?: pulse <= d_q[0]; default: b.bresp <= wi[0] ? SLVERR : DECERR; endcase end
  if (b.rv && b.rr) b.rv<=0; if (b.arv && b.arr) begin b.rv<=1; if (b.ara[7:2] < 5) begin b.rd<=r[b.ara[7:2]]; b.rresp<=OKAY; end else begin b.rd<=32'hdead_beef; b.rresp<=SLVERR; end end end
 assign ctrl = r[0];
endmodule
module t(input logic clk,rst_n,awv,wv,br,arv,rr, input logic [7:0] awa,ara, input logic [31:0] wd, input logic [3:0] ws, output logic awr,wr,bv,arr,rv, output logic [31:0] rd, ctrl, output logic [1:0] bresp,rresp, output logic pulse);
 axil_if i(.clk,.rst_n); assign i.awv=awv, i.wv=wv, i.br=br, i.arv=arv, i.rr=rr, i.awa=awa, i.ara=ara, i.wd=wd, i.ws=ws; assign {awr,wr,bv,arr,rv,rd,bresp,rresp}={i.awr,i.wr,i.bv,i.arr,i.rv,i.rd,i.bresp,i.rresp};
 regs u(.b(i.s),.ctrl,.pulse);
endmodule
