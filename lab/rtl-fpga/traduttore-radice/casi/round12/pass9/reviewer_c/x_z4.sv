interface apb(input logic clk); logic sel, en, we; logic [7:0] ad, wd, rd; modport s(input clk, sel, en, we, ad, wd, output rd);
 property p; @(posedge clk) en |-> sel; endproperty a_p: assert property (p) else $error("%m en without sel"); endinterface
module per(apb.s b, output logic [7:0] r); logic [7:0] m[4]; always_ff @(posedge b.clk) if (b.sel & b.en & b.we) m[b.ad[1:0]] <= b.wd; assign b.rd = m[b.ad[1:0]]; assign r = m[0]; endmodule
module z4(input clk, input [1:0] sel, input en, we, input [7:0] ad, wd, output [7:0] rd, r0, r1);
 apb x[2](clk); for (genvar i=0;i<2;i++) begin assign x[i].sel = sel[i]; assign x[i].en = en & |sel; assign x[i].we = we; assign x[i].ad = ad; assign x[i].wd = wd; end
 per p0(x[0], r0); per p1(x[1], r1); assign rd = sel[0] ? x[0].rd : x[1].rd;
endmodule
