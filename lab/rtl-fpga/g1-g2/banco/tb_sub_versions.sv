module sv_mon; initial $display("mon %m"); endmodule
module tb;
  reg clk = 0; reg [7:0] d = 5; wire [7:0] q;
  sv dut(.clk(clk), .d(d), .q(q));
  bind sv_leaf sv_mon u_mon();
  bind sv_reg sv_mon u_mon();
  bind sv_mid sv_mon u_mon();
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_sv: q %0d", q); $finish; end
endmodule
