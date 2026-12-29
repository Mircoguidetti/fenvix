interface axil_if #(parameter A=5, D=32); logic awv, awr, wv, wr, bv, br, arv, arr, rv, rr; logic [A-1:0] awa, ara; logic [D-1:0] wd, rd; logic [D/8-1:0] ws; logic [1:0] bresp;
 modport s(input awv, awa, wv, wd, ws, br, arv, ara, rr, output awr, wr, bv, bresp, arr, rv, rd); modport m(output awv, awa, wv, wd, ws, br, arv, ara, rr, input awr, wr, bv, bresp, arr, rv, rd); endinterface
module regs(input clk, rst_n, axil_if.s b, output logic [31:0] ctl); logic [31:0] r [4]; logic [1:0] wi; assign wi = b.awa[3:2]; assign b.awr = b.awv & b.wv & ~b.bv, b.wr = b.awr, b.arr = !b.rv;
 always_ff @(posedge clk) if (!rst_n) begin b.bv <= 0; b.rv <= 0; r <= '{default: '0}; end else begin
  if (b.awr) begin b.bv <= 1; b.bresp <= b.awa[4] ? 2'b10 : 2'b00; if (!b.awa[4]) for (int i=0;i<4;i++) if (b.ws[i]) r[wi][8*i +: 8] <= b.wd[i*8 +: 8]; end else if (b.br) b.bv <= 0;
  if (b.arv && b.arr) begin b.rv <= 1; b.rd <= b.ara[4] ? 32'hdeadbeef : r[b.ara[3:2]]; end else if (b.rr) b.rv <= 0; end
 assign ctl = r[0]; endmodule
module t(input clk, rst_n, awv, wv, br, arv, rr, input [4:0] awa, ara, input [31:0] wd, input [3:0] ws, output awr, bv, rv, output [31:0] rd, ctl, output [1:0] bresp);
 axil_if #(.A(5)) i(); assign i.awv = awv, i.wv = wv, i.br = br, i.arv = arv, i.rr = rr, i.awa = awa, i.ara = ara, i.wd = wd, i.ws = ws, awr = i.awr, bv = i.bv, rv = i.rv, rd = i.rd, bresp = i.bresp; regs u(.clk, .rst_n, .b(i.s), .ctl); endmodule
