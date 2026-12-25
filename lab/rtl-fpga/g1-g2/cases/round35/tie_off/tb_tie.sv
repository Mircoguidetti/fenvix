module tb;
  reg clk = 0; reg [7:0] d = 3; wire ready; wire [7:0] id, q; integer n = 0;
  tie dut(.clk(clk), .d(d), .ready(ready), .id(id), .q(q));
  always #5 clk = ~clk;
  always @(posedge ready) n = n + 1;
  initial begin
    if (!ready) $display("ERROR: not ready at reset"); else $display("ready, id %h", id);
    #32 $display("q %0d ready edges %0d", q, n); $finish;
  end
endmodule
