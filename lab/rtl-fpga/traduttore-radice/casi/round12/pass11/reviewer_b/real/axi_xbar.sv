// top=axil_xbar clocks=aclk=2
package axil_pkg;
 typedef struct packed { logic [31:0] addr; logic [2:0] prot; } ax_t;
 typedef struct packed { logic [31:0] data; logic [3:0] strb; } w_t;
 typedef enum logic [1:0] {OKAY=0, EXOKAY=1, SLVERR=2, DECERR=3} resp_e;
 typedef struct packed { logic [31:0] data; resp_e resp; } r_t;
 function automatic logic in_range(logic [31:0] a, logic [31:0] base, logic [31:0] mask); return (a & mask) == base; endfunction
endpackage
interface axil_if import axil_pkg::*; (input logic clk, input logic rstn);
 ax_t aw, ar; w_t w; r_t r; resp_e b;
 logic awvalid, awready, wvalid, wready, bvalid, bready, arvalid, arready, rvalid, rready;
 modport m(input clk, rstn, output aw, awvalid, w, wvalid, bready, ar, arvalid, rready, input awready, wready, b, bvalid, arready, r, rvalid);
 modport s(input clk, rstn, aw, awvalid, w, wvalid, bready, ar, arvalid, rready, output awready, wready, b, bvalid, arready, r, rvalid);
endinterface
module axil_regs import axil_pkg::*; #(parameter int N=8, parameter logic [31:0] ID=32'hdead0000)(axil_if.s bus, output logic [31:0] first);
 logic [31:0] regs [N]; localparam int AW=$clog2(N);
 logic awq_v, wq_v; ax_t awq; w_t wq;
 assign bus.awready = !awq_v; assign bus.wready = !wq_v;
 always_ff @(posedge bus.clk or negedge bus.rstn)
  if (!bus.rstn) begin awq_v<=0; wq_v<=0; bus.bvalid<=0; bus.b<=OKAY; awq<='0; wq<='0; for (int i=0;i<N;i++) regs[i]<= ID+32'(i); end
  else begin
   if (bus.awvalid && bus.awready) begin awq<=bus.aw; awq_v<=1; end
   if (bus.wvalid && bus.wready) begin wq<=bus.w; wq_v<=1; end
   if (bus.bvalid && bus.bready) bus.bvalid<=0;
   if (awq_v && wq_v && (!bus.bvalid || bus.bready)) begin
     for (int b=0;b<4;b++) if (wq.strb[b]) regs[awq.addr[2+:AW]][8*b+:8] <= wq.data[8*b+:8];
     bus.b <= resp_e'(awq.addr[31:AW+2] == 0 ? OKAY : SLVERR); bus.bvalid<=1; awq_v<=0; wq_v<=0; end
  end
 assign bus.arready = !bus.rvalid || bus.rready;
 always_ff @(posedge bus.clk or negedge bus.rstn)
  if (!bus.rstn) begin bus.rvalid<=0; bus.r<='{default:'0}; end
  else if (bus.arready) begin bus.rvalid<=bus.arvalid; if (bus.arvalid) bus.r <= '{data: regs[bus.ar.addr[2+:AW]], resp: resp_e'(bus.ar.prot[1] ? SLVERR : OKAY)}; end
 assign first = regs[0];
endmodule
module axil_xbar import axil_pkg::*; (input logic aclk, aresetn, input ax_t aw, ar, input w_t w, input logic awv, wv, br, arv, rr, output logic awrdy, wrdy, bv, arrdy, rv, output resp_e b, output r_t r, output logic [31:0] f [3]);
 axil_if s[3](aclk, aresetn);
 logic [1:0] wsel, rsel; logic wbusy, rbusy; logic [2:0] awready_v, wready_v, bvalid_v, arready_v, rvalid_v; resp_e [2:0] b_v; r_t [2:0] r_v;
 wire [1:0] wdec = in_range(aw.addr, 32'h0, 32'hffff_f000) ? 0 : in_range(aw.addr,32'h1000,32'hffff_f000) ? 1 : 2;
 wire [1:0] rdec = in_range(ar.addr, 32'h0, 32'hffff_f000) ? 0 : in_range(ar.addr,32'h1000,32'hffff_f000) ? 1 : 2;
 for (genvar i=0;i<3;i++) begin : g
  assign s[i].aw=aw; assign s[i].w=w; assign s[i].ar=ar;
  assign s[i].awvalid = awv && !wbusy && wdec==i; assign s[i].wvalid = wv && (wbusy ? wsel==i : (awv && wdec==i));
  assign s[i].bready = br && wsel==i; assign s[i].arvalid = arv && !rbusy && rdec==i; assign s[i].rready = rr && rsel==i;
  assign awready_v[i]=s[i].awready; assign wready_v[i]=s[i].wready; assign bvalid_v[i]=s[i].bvalid; assign b_v[i]=s[i].b; assign arready_v[i]=s[i].arready; assign rvalid_v[i]=s[i].rvalid; assign r_v[i]=s[i].r;
  axil_regs #(.N(4<<i), .ID(32'hdead_0000 | (i<<8))) u(.bus(s[i]), .first(f[i]));
 end
 assign awrdy = !wbusy && awready_v[wdec]; assign wrdy = wbusy ? wready_v[wsel] : awv && wready_v[wdec]; assign arrdy = !rbusy && arready_v[rdec];
 assign bv = bvalid_v[wsel]; assign b=resp_e'(b_v[wsel]); assign rv=rvalid_v[rsel]; assign r=r_v[rsel];
 always_ff @(posedge aclk or negedge aresetn) if (!aresetn) {wbusy,rbusy,wsel,rsel}<='0; else begin
  if (awv && awrdy) begin wbusy<=1; wsel<=wdec; end else if (bv && br) wbusy<=0;
  if (arv && arrdy) begin rbusy<=1; rsel<=rdec; end else if (rv && rr) rbusy<=0; end
endmodule
