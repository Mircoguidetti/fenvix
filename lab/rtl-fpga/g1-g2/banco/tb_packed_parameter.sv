module pkp_mon(input logic [31:0] a, b, c, e, f, g);
  initial #1 $display("mon %h %h %0d %0d %0d %0d", a, b, c, e, f, g);
endmodule
`ifndef PKP_P
`define PKP_P
`endif
module tb;
  logic clk = 0; logic [7:0] d = 8'd1, q;
  pkp `PKP_P dut(.clk(clk), .d(d), .q(q));
  bind pkp pkp_mon u_mon(.a(TAB[1]), .b(MSK[7]), .c(MAXV > -1), .e(CFG.b), .f(K / 4), .g($bits(M)));
  initial begin
    #5 clk = 1; #5 clk = 0;
    $display("tb_pkp: q %0d %h %h %b %0d %0d", q, dut.TAB[2], dut.TAB, dut.MSK[7], dut.MAXV, dut.CFG.a);
    $finish;
  end
endmodule
