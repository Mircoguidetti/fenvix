module j6(input clk, input a, output logic q, p); logic c=1; wire k=c&a; initial q=0; always @(posedge k) q<=~q; always @(posedge clk) c<=~c; always @(negedge c) p<=q; endmodule
