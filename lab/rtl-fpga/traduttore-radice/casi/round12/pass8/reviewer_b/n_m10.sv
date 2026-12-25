module t(input clk, input [1:0] en, input [7:0] d, input r, output logic [7:0] a,b);
 always @(posedge clk iff en) a<=d+a;
 always_ff @(posedge clk iff !r or posedge r) if (r) b<=0; else b<=b+d;
endmodule
