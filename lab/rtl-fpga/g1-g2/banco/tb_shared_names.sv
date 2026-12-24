module shn_mon(input logic [31:0] x); initial #7 $display("mon %m x %0d", x); endmodule
module tb;
  logic clk = 0; logic [7:0] d = 8'd5, q;
  shn dut(.clk(clk), .d(d), .q(q));
  bind `TARGET shn_mon u_mon(.x(`EXPR));
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_shn: q %0d", q); $finish; end
endmodule
