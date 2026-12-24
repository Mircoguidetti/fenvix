module tb; logic clk=0; logic [7:0] d=3; wire [7:0] q; always #5 clk=~clk; e1 u(clk,d,q);
initial begin repeat(3) begin @(posedge clk); e1_pkg::tick(clk); $display("%0t q %0d", $time, q); d = d+7; end $finish; end endmodule
