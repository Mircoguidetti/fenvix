module tb; logic clk=0, en=0, f=0; logic [7:0] a=0, o, o2; logic [31:0] b=0; t u(.*);
initial begin for (int i=1;i<6;i++) begin a = 8'(i*17); #10 clk=1; #1 $display("tick %0d a=%h o=%h o2=%h", i, a, o, o2); #9 clk=0; end $finish; end endmodule
