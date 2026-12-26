module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin : B y=1; for(int k=0;k<8;k++) begin : L if (a[k]) disable L; if (b[k]) disable B; y=y*2+k; end y=y+7; end
always_comb begin logic s; s=0; r=1; for(int k=0;k<8;k++) if(!s&&!a[k]) begin if(b[k]) s=1; else r=r*2+k; end if(!s) r=r+7; end

endmodule
