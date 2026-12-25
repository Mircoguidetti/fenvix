module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; always #5 clk=~clk; moi u(clk,d,q);
initial begin repeat(6) begin @(negedge clk); $display("%0t q %0d", $time, q); d = d+7; end $finish; end endmodule
