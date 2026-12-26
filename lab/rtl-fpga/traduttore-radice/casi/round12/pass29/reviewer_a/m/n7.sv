module n7(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; for (genvar g=0; g<8; g++) begin localparam bit K = P[g+:2]!=2'd1; if (K) assign o[g]=a[g]; else assign o[g]=~a[g]; end
endmodule
