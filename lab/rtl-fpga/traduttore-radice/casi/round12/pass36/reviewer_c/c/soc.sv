module soc import reg_pkg::*, tpu_pkg::*; (input logic clk, clk_mem, rst_n, te, scan_mode, scan_rst_n,
  input logic req, we, input logic [5:0] addr, input logic [31:0] wdata, input logic [3:0] be, output logic [31:0] rdata, output logic err, irq,
  input logic mv, input logic [31:0] md, output logic mrdy, output logic [31:0] res, output logic rv, input logic rr, output logic [15:0] tail);
  reg2hw_t r; hw2reg_t h; logic done, iv, ir, full, empty; logic [31:0] din, dout; logic ov; logic [31:0] perf; logic rc, rm, g;
  rst_sync rs0(.clk(clk), .arst_n(rst_n), .scan_mode, .scan_rst_n, .rst_n(rc)); rst_sync rs1(.clk(clk_mem), .arst_n(rst_n), .scan_mode, .scan_rst_n, .rst_n(rm));
  d1 regs(.clk_i(clk), .rst_ni(rc), .req, .we, .addr, .wdata, .be, .rdata, .err, .reg2hw(r), .hw2reg(h), .intr_o(irq));
  always_ff @(posedge clk or negedge rc) if (!rc) perf <= '0; else if (iv && ir) perf <= perf + 1;
  always_comb begin h = '0; h.intr.d = {7'b0, done} | r.intr.q; h.intr.de = done; h.perf.d = perf; end
  afifo #(.W(32), .A(3)) fin(.wclk(clk_mem), .wrst_n(rm), .winc(mv), .wdata(md), .wfull(full), .rclk(clk), .rrst_n(rc), .rinc(ir), .rdata(din), .rempty(empty), .wlevel());
  assign mrdy = ~full; assign iv = ~empty;
  cg cg_a(.clk, .en(r.ch[0].en.q | r.ch[1].en.q), .te, .gclk(g));
  a1 #(.N(4)) core(.clk(g), .rst_n(rc), .start(r.ch[0].en.q & r.ch[0].en.qe), .din, .in_valid(iv), .in_ready(ir), .shift(r.ch[1].base.q[4:0]), .len(r.ch[1].base.q[15:8]), .dout, .out_valid(ov), .done);
  logic fe; afifo #(.W(32), .A(2)) fo(.wclk(g), .wrst_n(rc), .winc(ov), .wdata(dout), .wfull(), .rclk(clk_mem), .rrst_n(rm), .rinc(rr), .rdata(res), .rempty(fe), .wlevel()); assign rv = ~fe;
  logic [31:0] bfr [16]; logic [3:0] bp; always_ff @(posedge clk_mem or negedge rm) if (!rm) bp <= '0; else if (rr & rv) bp <= bp + 1; always_ff @(posedge clk_mem) if (rr & rv) bfr[bp] <= res;
  logic [15:0] tb0; b1 fpu(.clk_i(g), .rst_ni(rc), .op({3{dout[18:0]}}), .rm(r.ch[2].base.q[2:0]), .v(ov), .neg(r.ch[2].base.q[4:3]), .r0(tb0), .r1(), .r2(), .f(), .vo()); 
  always_ff @(posedge g) tail <= tb0 ^ bfr[r.ch[3].base.q[3:0]][15:0];
endmodule
