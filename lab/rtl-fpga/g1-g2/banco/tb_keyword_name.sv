module kwn_mon(input logic [31:0] x); initial #7 $display("mon x %0d", x); endmodule
module tb;
  logic clk = 0; logic [7:0] d = 8'd4, q;
  kwn dut(.clk(clk), .d(d), .q(q));
`ifdef KWN_READ
  bind kwn kwn_mon u_mon(.x(\import ));
`else
  bind kwn kwn_mon u_mon(.x(q));
`endif
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_kwn: q %0d", q); $finish; end
endmodule
