module tb; reg clk=0; reg [7:0] d=3; wire [7:0] q; always #5 clk=~clk; f3 u(clk,d,q);
f3_pkg::C c;
initial begin c = new; repeat(3) begin @(negedge clk); f3_pkg::post(2); c.run(); $display("%0t q %0d n %0d c %0d", $time, q, f3_pkg::n, c.c); d = d+7; end $finish; end endmodule
