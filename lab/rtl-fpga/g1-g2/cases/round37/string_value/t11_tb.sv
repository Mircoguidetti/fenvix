module tb; reg clk=0; reg [7:0] d=1; wire [23:0] q; t11 dut(.clk(clk),.d(d),.q(q));
 initial begin #3 clk=1; #2 $display("%h", q); $finish; end
endmodule
