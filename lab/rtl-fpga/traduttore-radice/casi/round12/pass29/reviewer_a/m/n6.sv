module n6(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; for (genvar g=0; g<8; g++) begin assign o[g]=(P[g+:2]!=2'd1) ? a[g] : ~a[g]; end
endmodule
