module t(input clk, input [3:0] a, output logic [3:0] y,e,y1,e1,y2,e2);
always_comb begin casez(a) 4'b1x00: y=1; 4'b1?00: y=2; default: y=3; endcase end
always_comb e = (a==4'b1100||a==8)?2:3;
always_comb begin casex(a) 4'b1x0z: y1=1; 4'bxx11: y1=2; default: y1=3; endcase end
always_comb e1 = (a[3]&&!a[1])?1:(a[1:0]==3)?2:3;
always_comb begin case(a) 4'b1x0z: y2=1; 4'b0011: y2=2; default: y2=3; endcase end
always_comb e2 = a==3?2:3;
endmodule
