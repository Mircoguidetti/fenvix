module t(input clk, input [15:0] a,b, input [1:0] i,j, output logic [15:0] y,e,y1,e1,y2,e2,y3,e3);
logic [3:0][3:0] v,w,x; logic [0:3][0:3] z; assign z=a;
always_comb begin v=a; v[i][j]=b[0]; v[i+:1]=b[3:0]; y=v; end always_comb begin e=a; e[4*i+j]=b[0]; e[4*i+:4]=b[3:0]; end
always_comb begin w=a; w[i][j-:2]=b[1:0]; y1=w; end 
always_comb begin e1=a; if (j>0) e1[4*i+j-:2]=b[1:0]; else e1[4*i]=b[1]; end
assign y2=z[i][j]; assign e2=a[15-(4*i+j)]; assign y3=z[i][1:2]; assign e3=(a>>(12-4*i+1))&3;
endmodule
