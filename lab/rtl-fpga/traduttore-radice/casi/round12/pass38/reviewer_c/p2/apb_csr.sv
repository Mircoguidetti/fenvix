interface apb_if #(parameter AW=8, DW=32)(input logic pclk, presetn); logic psel, penable, pwrite, pready, pslverr; logic [AW-1:0] paddr; logic [DW-1:0] pwdata, prdata; logic [DW/8-1:0] pstrb;
  modport slave(input pclk, presetn, psel, penable, pwrite, paddr, pwdata, pstrb, output pready, pslverr, prdata, import wr); modport master(output psel, penable, pwrite, paddr, pwdata, pstrb, input pready, pslverr, prdata);
  function automatic logic wr(); return psel & penable & pwrite; endfunction endinterface
package csr_pkg; typedef struct packed { struct packed { logic [3:0] mode; logic en; } ctrl; logic [15:0] len; union packed { logic [31:0] w; struct packed { logic [15:0] hi, lo; } h; } base; } csr_t; localparam csr_t RST = '{ctrl:'{mode:4'h3,en:1'b0}, len:16'd64, base:32'h8000_0000}; endpackage
module csr import csr_pkg::*; (apb_if.slave s, output csr_t o, input logic [7:0] ev, output logic irq);
  csr_t r; logic [7:0] ist, ien; logic [31:0] m; always_comb for (int i=0;i<4;i++) m[8*i+:8] = {8{s.pstrb[i]}};
  always_ff @(posedge s.pclk or negedge s.presetn) if (!s.presetn) begin r <= RST; ist <= 0; ien <= 0; end else begin ist <= ist | ev;
    if (s.wr()) unique case (s.paddr[7:2]) 0: r.ctrl <= (r.ctrl & ~m[4:0]) | (s.pwdata[4:0] & m[4:0]); 1: r.len <= (r.len & ~m[15:0]) | (s.pwdata[15:0] & m[15:0]); 2: r.base.w <= (r.base.w & ~m)|(s.pwdata & m); 3: ist <= (ist & ~(s.pwdata[7:0] & m[7:0])) | ev; 4: if (s.pstrb[0]) ien <= s.pwdata[7:0]; default: ; endcase end
  always_comb begin s.prdata = '0; s.pslverr = 0; case (s.paddr[7:2]) 0: s.prdata = 32'(r.ctrl); 1: s.prdata = {16'h0, r.len}; 2: s.prdata = {r.base.h.hi, r.base.h.lo}; 3: s.prdata[7:0] = ist; 4: s.prdata[7:0] = ien; default: s.pslverr = s.psel & s.penable; endcase end
  assign s.pready = 1'b1; assign irq = |(ist & ien); assign o = r;
endmodule
module apb_csr import csr_pkg::*;(input logic clk, rst_n, psel, penable, pwrite, input logic [7:0] paddr, input logic [31:0] pwdata, input logic [3:0] pstrb, output logic [31:0] prdata, output logic pready, pslverr, input logic [7:0] ev, output logic irq, output csr_t o);
  apb_if b(clk, rst_n); assign b.psel=psel; assign b.penable=penable; assign b.pwrite=pwrite; assign b.paddr=paddr; assign b.pwdata=pwdata; assign b.pstrb=pstrb; assign prdata=b.prdata; assign pready=b.pready; assign pslverr=b.pslverr; csr u(.s(b),.o,.ev,.irq);
endmodule
