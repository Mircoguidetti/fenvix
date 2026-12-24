// hierarchical read of a signal inside a chip sub-module
module tb;
  reg clk = 0; reg [7:0] d = 8'h05; wire [7:0] q;
  h dut(.clk(clk), .d(d), .q(q));
  initial begin repeat (4) begin #5 clk = 1; #5 clk = 0; end $display("tb_h3: q %0d t %0d", q, dut.u_m.t); $finish; end
endmodule
