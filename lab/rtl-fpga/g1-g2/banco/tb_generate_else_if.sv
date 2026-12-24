// a monitor bound with no connections into every leaf: the same paths with the chip and the wrapper
module mon; initial $display("mon %m"); endmodule
module tb;
  reg clk = 0; reg [7:0] d = 8'h05; wire [7:0] q;
  ei dut(.clk(clk), .d(d), .q(q));
  bind leaf mon u_mon();
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_ei: q %0d", q); $finish; end
endmodule
