module tro_mon; int id; initial begin id = tb.n; tb.n++; $display("mon %m id %0d", id); end endmodule
module tb;
  int n = 0;
  logic clk = 0; logic [7:0] d = 8'd5, q;
  tro dut(.clk(clk), .d(d), .q(q));
  bind tro_leaf tro_mon u_mon();
  bind tro_mid tro_mon u_mid();
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_tro: q %0d n %0d", q, n); $finish; end
endmodule
