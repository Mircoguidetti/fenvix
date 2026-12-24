module tb; reg clk; wire [7:0] q; e2 dut(.clk(clk), .q(q));
 initial begin clk = 0; repeat (3) begin #5 clk = 1; #5 clk = 0; $display("%h", q); end $finish; end endmodule
