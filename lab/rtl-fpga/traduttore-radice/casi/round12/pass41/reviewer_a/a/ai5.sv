// two-bank buffer with byte enables, registered output, clock gate, scan
module sub_icg(input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module sub_ram #(parameter D = 32, W = 32)(input logic clk, ce, input logic [W/8-1:0] we, input logic [$clog2(D)-1:0] a, input logic [W-1:0] d, output logic [W-1:0] q);
  logic [W-1:0] m [D]; always_ff @(posedge clk) if (ce) begin for (int i = 0; i < W/8; i++) if (we[i]) m[a][i*8 +: 8] <= d[i*8 +: 8]; if (we == 0) q <= m[a]; end endmodule
module pingpong(input logic clk, rst_n, te, se, si, input logic wv, input logic [3:0] wbe, input logic [31:0] wd, output logic wr, input logic rr, output logic rv, output logic [31:0] rd, output logic so);
  logic wb, rb; logic [1:0] full; logic [4:0] wp, rp; logic gc, rv_q; logic [31:0] q [2]; logic rb_q;
  assign wr = !full[wb]; wire w = wv & wr; wire r = full[rb] & (rr | !rv);
  sub_icg i(.clk, .en(w | r | rv | se), .te, .g(gc));
  always_ff @(posedge gc or negedge rst_n) if (!rst_n) begin {wb, rb, full, wp, rp, rv_q, rb_q} <= '0; end else if (se) {wb, rb, full, wp, rp, rv_q, rb_q} <= {rb, full, wp, rp, rv_q, rb_q, si}; else begin
    if (w) begin wp <= wp + 1; if (&wp) begin full[wb] <= 1; wb <= ~wb; end end
    if (r) begin rp <= rp + 1; rb_q <= rb; if (&rp) begin full[rb] <= 0; rb <= ~rb; end end
    if (r) rv_q <= 1; else if (rr) rv_q <= 0; end
  for (genvar b = 0; b < 2; b++) begin : k wire sw = w && wb == b; wire sr = r && rb == b; sub_ram u(.clk(gc), .ce(sw | sr), .we(sw ? wbe : 4'b0), .a(sw ? wp : rp), .d(wd), .q(q[b])); end
  assign rv = rv_q; assign rd = q[rb_q]; assign so = rb_q;
endmodule
