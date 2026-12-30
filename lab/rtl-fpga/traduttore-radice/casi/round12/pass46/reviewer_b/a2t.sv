module tb; logic clk=0; logic [7:0] m; logic [3:0] a; wire [3:0] y; a2 u(clk,m,a,y);
initial begin m=8'hff; a=4'hf; #1 clk=1; #1 $display("m=ff a=f y=%b (standard: 1110)", y); $finish; end endmodule
