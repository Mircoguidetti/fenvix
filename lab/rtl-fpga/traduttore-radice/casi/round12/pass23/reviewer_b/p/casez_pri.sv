module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casez ({a[3:0],b[1:0]}) 6'b1?????: y=1; 6'b?1??1?: y=2; 6'b??1???: y=3; 6'b???100: y=4; default: y=0; endcase
always_comb if (a[3]) r=1; else if (a[2]&&b[1]) r=2; else if (a[1]) r=3; else if (a[0]&&b[1:0]==0) r=4; else r=0;

endmodule
