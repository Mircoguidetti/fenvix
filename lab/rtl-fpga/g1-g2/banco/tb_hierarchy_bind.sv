// a monitor bound with no connections into every leaf: prints its path once
module mon; initial $display("mon %m"); endmodule
module tb;
  reg clk = 0; reg [7:0] d = 8'h05; wire [7:0] q;
  h dut(.clk(clk), .d(d), .q(q));
  bind leaf mon u_mon();
  bind mid mon u_mon2();
  initial begin repeat (4) begin #5 clk = 1; #5 clk = 0; end $display("tb_h: q %0d", q); $finish; end
endmodule
