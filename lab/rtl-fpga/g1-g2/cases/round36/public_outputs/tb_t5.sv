module tb; logic clk=0, d=1; wire a,b,c,f,q;
 t5 dut(.*);
 initial $display("t0 a%b b%b c%b f%b", a,b,c,f);
 always @(posedge a) $display("up a"); always @(posedge b) $display("up b"); always @(posedge c) $display("up c");  always @(posedge f) $display("up f");
 initial begin #5 clk=1; #1 $display("a%b b%b c%b f%b q%b", a,b,c,f,q); $finish; end
endmodule
