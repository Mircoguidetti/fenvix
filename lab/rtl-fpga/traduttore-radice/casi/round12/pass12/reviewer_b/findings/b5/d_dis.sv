//T d_dis
module d_dis(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb begin : blk y=0; z=0; for (int k=0;k<8;k++) begin : in if (a[k]) disable blk; if (b[k]) disable in; y=y+1; z=z+k; end end
endmodule
