module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; always #5 clk=~clk; a3 u(clk,d,q);
initial begin repeat(4) begin @(posedge clk); a3_pkg::settle(); $display("%0t q %0d", $time, q); d = d+7; end $finish; end endmodule
