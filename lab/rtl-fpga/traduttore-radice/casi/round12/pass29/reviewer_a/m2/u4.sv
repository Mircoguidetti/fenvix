// localparam [7:0] P = 8'h35; for (genvar g=0; g<8; g++) begin if (P[g+1 -: 3] == 3'd2) assign o[g]=a[g]; else assign o[g]=~a[g]; end
module u4(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h35; for (genvar g=0; g<8; g++) begin if (P[g+1 -: 3] == 3'd2) assign o[g]=a[g]; else assign o[g]=~a[g]; end
endmodule
