module tb; reg clk=0; reg [7:0] d=1; wire [47:0] q; t10 dut(.clk(clk),.d(d),.q(q));
 initial begin #3 clk=1; #2 $display("%h", q); $finish; end
endmodule
