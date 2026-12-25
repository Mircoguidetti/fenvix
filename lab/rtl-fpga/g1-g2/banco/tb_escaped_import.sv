module esi_mon(input logic [31:0] x); initial #1 $display("mon x %0d", x); endmodule
module tb;
  logic clk = 0; logic [7:0] d = 8'd4, q;
  esi dut(.clk(clk), .d(d), .q(q));
  bind esi esi_mon u_mon(.x(K));
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_esi: q %0d", q); $finish; end
endmodule
