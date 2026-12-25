module dd14(input clk, input [3:0] a, output logic [3:0] q); 
 logic [3:0] k; clocking cb @(posedge clk); input a; endclocking
 always @(posedge clk) begin : blk integer i; for (i=0;i<4;i=i+1) k[i] = a[3-i]; q <= k; end
endmodule
