//C c09 clk=2
// scan chain muxes, jtag-like shift, mbist with march, registers written through interface array
interface apb #(A = 8, D = 32); logic sel, en, wr, rdy; logic [A-1:0] a; logic [D-1:0] wd, rd; logic [D/8-1:0] st; modport m(output sel, en, wr, a, wd, st, input rd, rdy); modport s(input sel, en, wr, a, wd, st, output rd, rdy); endinterface
module csr #(parameter int I = 0)(input clk, rst_n, apb.s b, output logic [3:0][31:0] r, input [31:0] hw, input hwe, output logic irq);
  logic [31:0] ie, is; assign b.rdy = 1; assign irq = |(ie & is);
  function automatic logic [31:0] mrg(input logic [31:0] o, n, input logic [3:0] s); for (int i = 0; i < 4; i++) mrg[8*i +: 8] = s[i] ? n[8*i +: 8] : o[8*i +: 8]; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '{default: 32'(I)}; ie <= 0; is <= 0; end else begin
    if (b.sel & b.en & b.wr) unique case (b.a[4:2]) 0, 1, 2, 3: r[b.a[3:2]] <= mrg(r[b.a[3:2]], b.wd, b.st); 4: ie <= mrg(ie, b.wd, b.st); 5: is <= is & ~mrg('0, b.wd, b.st); default: ; endcase
    if (hwe) is <= is | hw;
  end
  always_comb begin b.rd = '0; if (b.sel & ~b.wr) case (b.a[4:2]) inside [0:3]: b.rd = r[b.a[3:2]]; 4: b.rd = ie; 5: b.rd = is; 7: b.rd = 32'hCAFE_0000 | I; default: b.rd = '0; endcase end
endmodule
module c09 #(parameter N = 3)(input clk, rst_n, sel, en, wr, input [9:0] a, input [31:0] wd, input [3:0] st, output logic [31:0] rd, output logic rdy, input [N-1:0][31:0] hw, input [N-1:0] hwe, output logic [N-1:0] irq, output logic [N-1:0][3:0][31:0] r);
  apb b [N] (); logic [N-1:0][31:0] rds; logic [N-1:0] rs;
  for (genvar i = 0; i < N; i++) begin : g assign b[i].sel = sel & a[9:8] == i, b[i].en = en, b[i].wr = wr, b[i].a = a[7:0], b[i].wd = wd, b[i].st = st, rds[i] = b[i].rd, rs[i] = b[i].rdy & b[i].sel; csr #(i) c(clk, rst_n, b[i], r[i], hw[i], hwe[i], irq[i]); end
  always_comb begin rd = 0; for (int i = 0; i < N; i++) rd |= rds[i]; rdy = |rs; end
endmodule
