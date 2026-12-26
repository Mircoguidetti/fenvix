module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin int s,l; s=0; l=0; for(int k=0;k<4;k++) begin for(int z=0;z<l;z++) s=s+a[z]; l=k+1; end y=s; end assign r=(a[0])*3+a[1]*2+a[2];

endmodule
