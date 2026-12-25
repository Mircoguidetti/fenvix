module tb; reg clk = 0; reg [7:0] d = 3; wire [7:0] q; wire one; integer ones = 0;
  cb dut(.clk(clk), .d(d), .q(q), .one(one));
  always @(posedge one) begin ones = ones + 1; $display("one up %0t", $time); end
  always @(dut.one) $display("one %b %0t", dut.one, $time);
  initial begin repeat (3) begin #5 clk = 1; #5 clk = 0; end $display("q %h ones %0d", q, ones); $finish; end
endmodule
