module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; always #5 clk=~clk; f1 u(clk,d,q);
int r;
initial begin repeat(3) begin @(negedge clk); f1_pkg::log(r); $display("%0t q %0d r %0d", $time, q, r); d = d+7; end $finish; end endmodule
