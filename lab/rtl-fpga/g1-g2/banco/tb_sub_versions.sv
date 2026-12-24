module tb;
  reg clk = 0; reg [7:0] d = 5; wire [7:0] q;
  sv dut(.clk(clk), .d(d), .q(q));
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_sv: q %0d", q); $finish; end
endmodule
