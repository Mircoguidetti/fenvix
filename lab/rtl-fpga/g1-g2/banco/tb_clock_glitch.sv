// a clock glitch at the first edge: two rising edges in the same time step, separated by #0
module tb;
  reg clk = 0; reg [7:0] d = 8'h01; wire [7:0] q;
  ac2 dut(.clk(clk), .d(d), .q(q));
  always @(q) $display("tb_ac2: q %h at %0t", q, $time);
  initial begin
    #5 clk = 1; #0 clk = 0; #0 clk = 1;
    repeat (8) begin #5 clk = 0; #5 clk = 1; end
    #5 $display("tb_ac2: end q %h", q);
    $finish;
  end
endmodule
