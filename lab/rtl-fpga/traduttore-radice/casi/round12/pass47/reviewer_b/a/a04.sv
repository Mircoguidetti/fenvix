// AXI-lite slave through an interface, byte strobes, W1C and read-to-clear, error responses
interface axil #(parameter A = 8) (input logic clk, rst_n); logic awv, awr, wv, wr, bv, br, arv, arr, rv, rr; logic [A-1:0] awa, ara; logic [31:0] wd, rd; logic [3:0] ws; logic [1:0] bresp, rresp;
  modport s (input clk, rst_n, awv, awa, wv, wd, ws, br, arv, ara, rr, output awr, wr, bv, bresp, arr, rv, rd, rresp);
  modport m (output awv, awa, wv, wd, ws, br, arv, ara, rr, input awr, wr, bv, bresp, arr, rv, rd, rresp); endinterface
module regs (axil.s b, input logic [7:0] ev, output logic irq, output logic [31:0] ctl [4]);
  logic awh, wh; logic [7:0] aq; logic [31:0] dq; logic [3:0] sq; logic [7:0] st, en; logic [15:0] cnt;
  assign b.awr = ~awh, b.wr = ~wh, b.arr = ~b.rv | b.rr;
  wire go = awh & wh & (~b.bv | b.br);
  for (genvar i = 0; i < 4; i++) begin : r always_ff @(posedge b.clk, negedge b.rst_n) if (!b.rst_n) ctl[i] <= 32'(i * 'h11); else if (go && aq[7:2] == 6'(i)) foreach (sq[k]) if (sq[k]) ctl[i][8*k +: 8] <= dq[8*k +: 8]; end
  always_ff @(posedge b.clk, negedge b.rst_n) if (!b.rst_n) begin {awh, wh, b.bv, b.rv} <= '0; aq <= '0; dq <= '0; sq <= '0; b.bresp <= 0; b.rresp <= 0; b.rd <= 0; st <= 0; en <= 0; cnt <= 0; end
    else begin
      if (b.awv && b.awr) begin awh <= 1; aq <= b.awa; end
      if (b.wv && b.wr) begin wh <= 1; dq <= b.wd; sq <= b.ws; end
      if (b.bv && b.br) b.bv <= 0;
      st <= st | ev; cnt <= cnt + 16'($countones(ev));
      if (go) begin awh <= 0; wh <= 0; b.bv <= 1; b.bresp <= aq[7:2] inside {[0:5]} ? 2'b00 : 2'b10;
        case (aq[7:2]) 4: if (sq[0]) st <= (st & ~dq[7:0]) | ev; 5: if (sq[0]) en <= dq[7:0]; default: ; endcase end
      if (b.rv && b.rr) b.rv <= 0;
      if (b.arv && b.arr) begin b.rv <= 1; b.rresp <= '0;
        unique case (b.ara[7:2]) inside [0:3]: b.rd <= ctl[b.ara[3:2]]; 4: b.rd <= {24'd0, st}; 5: b.rd <= 32'(en); 6: begin b.rd <= 32'(cnt); cnt <= 16'($countones(ev)); end default: begin b.rd <= 32'hDEAD_BEEF; b.rresp <= 2'b11; end endcase end
    end
  assign irq = |(st & en);
endmodule
module a04 (input logic clk, rst_n, awv, wv, br, arv, rr, input logic [7:0] awa, ara, input logic [31:0] wd, input logic [3:0] ws, input logic [7:0] ev, output logic awr, wr, bv, arr, rv, irq, output logic [1:0] bresp, rresp, output logic [31:0] rd, output logic [31:0] ctl [4]);
  axil b (.clk, .rst_n); regs u (.b(b), .*);
  assign b.awv = awv, b.wv = wv, b.br = br, b.arv = arv, b.rr = rr, b.awa = awa, b.ara = ara, b.wd = wd, b.ws = ws;
  assign {awr, wr, bv, arr, rv, bresp, rresp, rd} = {b.awr, b.wr, b.bv, b.arr, b.rv, b.bresp, b.rresp, b.rd};
endmodule
