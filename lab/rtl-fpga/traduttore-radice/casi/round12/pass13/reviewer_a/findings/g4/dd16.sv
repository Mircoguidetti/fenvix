module dd16(input clk, input [3:0] a, output logic [3:0] q); 
 always @(*) if (0) q = a; else q = ~a; let mx(x,y) = x > y ? x : y; wire [3:0] m = mx(a, q); property p; @(posedge clk) a |-> q; endproperty assert property (p); cover property (@(posedge clk) a[0]); assume property (@(posedge clk) disable iff (a[1]) a[0] |=> 1);
endmodule
