module tb; logic clk=0; logic [7:0] d=4; wire [7:0] q; t14 dut(.clk(clk),.d(d),.q(q));
 initial begin #3 clk=1; #2 $display("%h %h", q, t14_pkg::cfg_A_W); $finish; end
endmodule
