// apb control registers, w1c irq, shadow, counters 64 bit, performance, lock
module csr #(parameter int NCH = 4) (input logic pclk, presetn, psel, penable, pwrite, input logic [11:0] paddr, input logic [31:0] pwdata, input logic [3:0] pstrb,
  output logic [31:0] prdata, output logic pready, pslverr, input logic [NCH-1:0] ev_i, input logic [NCH-1:0][15:0] stat_i, output logic irq_o, output logic [NCH-1:0] en_o, output logic [NCH-1:0][31:0] base_o);
  typedef struct packed { logic [15:0] thr; logic [6:0] rsv; logic irqen; logic [3:0] prio_; logic [2:0] md; logic en; } ctrl_t;
  localparam ctrl_t CTRL_RST = '{thr: 16'h100, prio_: 4'h3, default: '0};
  localparam ctrl_t CTRL_MSK = '{thr: '1, irqen: 1'b1, prio_: '1, md: '1, en: 1'b1, default: '0};
  ctrl_t [NCH-1:0] ctrl_q; logic [NCH-1:0] irq_q; logic [NCH-1:0][63:0] cnt_q; logic lock_q; logic [31:0] snap_q;
  wire wr = psel & penable & pwrite & pready; wire rd = psel & ~pwrite;
  wire [3:0] blk = paddr[11:8]; wire [5:0] off = paddr[7:2];
  function automatic logic [31:0] merge(logic [31:0] o, n, logic [3:0] s); for (int i = 0; i < 4; i++) merge[8*i+:8] = s[i] ? n[8*i+:8] : o[8*i+:8]; endfunction
  always_ff @(posedge pclk or negedge presetn) begin
    if (!presetn) begin ctrl_q <= {NCH{CTRL_RST}}; base_o <= '0; irq_q <= '0; cnt_q <= '0; lock_q <= '0; snap_q <= '0; end
    else begin
      for (int c = 0; c < NCH; c++) begin
        if (ev_i[c] && ctrl_q[c].en) cnt_q[c] <= cnt_q[c] + 1;
        if (ev_i[c] && stat_i[c] > ctrl_q[c].thr) irq_q[c] <= 1'b1;
        else if (wr && blk == 4'hf && off == 0 && pstrb[0] && pwdata[c]) irq_q[c] <= 1'b0;
      end
      if (wr && blk < NCH && !lock_q) case (off)
        6'h0: ctrl_q[blk[$clog2(NCH)-1:0]] <= merge(ctrl_q[blk[$clog2(NCH)-1:0]], pwdata, pstrb) & CTRL_MSK;
        6'h1: base_o[blk[$clog2(NCH)-1:0]] <= merge(base_o[blk[$clog2(NCH)-1:0]], pwdata, pstrb);
        default: ;
      endcase
      if (wr && blk == 4'hf && off == 6'h1) lock_q <= pwdata == 32'h1ACCE551 ? 1'b0 : 1'b1;
      if (rd && !penable && off == 6'h2 && blk < NCH) snap_q <= cnt_q[blk[$clog2(NCH)-1:0]][63:32];
    end
  end
  always_comb begin
    prdata = 32'hdead_beef; pslverr = 1'b0; pready = 1'b1;
    priority casez ({blk, off})
      {4'b00??, 6'h0}: prdata = ctrl_q[blk[1:0]];
      {4'b00??, 6'h1}: prdata = base_o[blk[1:0]];
      {4'b00??, 6'h2}: prdata = cnt_q[blk[1:0]][31:0];
      {4'b00??, 6'h3}: prdata = snap_q;
      {4'b00??, 6'h4}: prdata = {16'h0, stat_i[blk[1:0]]};
      {4'hf, 6'h0}: prdata = 32'(irq_q);
      {4'hf, 6'h1}: prdata = {31'b0, lock_q};
      default: pslverr = psel & penable;
    endcase
  end
  always_comb for (int c = 0; c < NCH; c++) en_o[c] = ctrl_q[c].en;
  always_comb begin irq_o = 0; for (int c = 0; c < NCH; c++) irq_o |= irq_q[c] & ctrl_q[c].irqen; end
endmodule
