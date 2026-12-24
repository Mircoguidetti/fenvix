module tb;
  reg clk = 0; reg [7:0] d = 8'h03; wire [7:0] q;
  pm dut(.clk(clk), .d(d), .q(q));
  pm #(.STEP(8'd1)) dut2(.clk(clk), .d(d), .q());
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("tb_pm0: q %0d STEP %0d", q, dut.STEP); $finish; end
endmodule
