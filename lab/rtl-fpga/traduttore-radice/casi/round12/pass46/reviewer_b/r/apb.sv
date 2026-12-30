`define FLOP(q,d,r) always_ff @(posedge pclk or negedge presetn) if (!presetn) q <= r; else q <= d;
module apb (input pclk, presetn, psel, penable, pwrite, input [11:0] paddr, input [31:0] pwdata, input [3:0] pstrb, output logic [31:0] prdata, output pready, output logic pslverr, input [7:0] irq_i, output irq_o, output [3:0][15:0] cfg_o);
 logic [31:0] ctrl_q, ctrl_d, ie_q, ie_d; logic [7:0] ip_q, ip_d, irq_q; logic [3:0][15:0] cfg_q, cfg_d; logic [1:0] cnt_q, cnt_d; wire acc = psel & penable; wire wen = acc & pwrite & pready;
 function automatic logic [31:0] be(input logic [31:0] o, n, input logic [3:0] s); for (int i=0;i<4;i++) be[i*8+:8] = s[i] ? n[i*8+:8] : o[i*8+:8]; endfunction
 assign pready = ~|cnt_q; assign cnt_d = psel & ~penable ? paddr[3:2] : cnt_q - 2'(cnt_q != 0);
 always_comb begin ctrl_d = ctrl_q; ie_d = ie_q; cfg_d = cfg_q; ip_d = ip_q | (irq_i & ~irq_q); prdata = 32'hdead_beef; pslverr = 1'b0;
  casez (paddr) 12'h000: begin prdata = ctrl_q; if (wen) ctrl_d = be(ctrl_q, pwdata, pstrb); end 12'h004: begin prdata = ie_q; if (wen) ie_d = be(ie_q, pwdata, pstrb); end 12'h008: begin prdata = {24'd0, ip_q}; if (wen) ip_d &= ~pwdata[7:0]; end
   12'h01?: begin prdata = {16'h0, cfg_q[paddr[3:2]]}; if (wen) cfg_d[paddr[3:2]] = pwdata; end default: pslverr = acc; endcase end
 `FLOP(ctrl_q, ctrl_d, 32'h8000_0001) `FLOP(ie_q, ie_d, '0) `FLOP(ip_q, ip_d, '0) `FLOP(irq_q, irq_i, '0) `FLOP(cnt_q, cnt_d, '0) `FLOP(cfg_q, cfg_d, {4{16'hA5}})
 assign irq_o = |(ip_q & ie_q[7:0]) & ctrl_q[0]; assign cfg_o = cfg_q;
endmodule
