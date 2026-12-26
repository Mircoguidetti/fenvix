module pop(input clk, input [1023:0] d, output logic [10:0] q); logic [10:0] t; always_comb begin t=0; for(int i=0;i<1024;i++) t+=d[i]; end always_ff @(posedge clk) q<=t; endmodule
