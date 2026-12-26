module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; for(int k=0;k<8;k=k+1) if(a[k]) begin y=k; break; end end always_comb begin r=0; for(int k=7;k>=0;k--) if (a[k]) r=k; end

endmodule
