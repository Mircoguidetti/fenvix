module t(input clk, input [7:0] a, input c, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3);
always_comb begin case (a+a) 9'h100: y=1; 8'h00: y=2; default y=3; endcase end assign e=a==128?1:a==0?2:3;
always_comb begin case (1'b1) (a+a>255): y1=1; a[3:0]+a[7:4]==5'd16: y1=2; default y1=3; endcase end assign e1=a==0? 3: a[7]?3: ({1'b0,a[3:0]}+a[7:4]==16)?2:3;
always_comb begin y2=a+a>255; e2=a[7]; end
always_comb begin y3=0; for (logic [3:0] i=0;i<10;i++) y3=y3+i; e3=45; end
endmodule
