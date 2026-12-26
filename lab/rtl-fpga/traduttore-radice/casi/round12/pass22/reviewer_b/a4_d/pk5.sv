module t(input clk, input [23:0] a, input [15:0] b, input [1:0] i, output logic [23:0] y,e,y1,e1,y2,e2);
logic [2:0][7:0] v,w; 
always_comb begin v=a; v[i]=b[7:0]; y=v; end always_comb begin e=a; if (i<3) e[8*i+:8]=b[7:0]; end
always_ff @(posedge clk) begin w[i][3:0]<=b[3:0]; w[i][7:4]<=a[3:0]; end assign y1=w;
always_ff @(posedge clk) if (i<3) begin e1[8*i+:8]<={a[3:0],b[3:0]}; end
always_comb begin v2=a; for(int k=0;k<3;k++) v2[2-k][7-:3]=b[3*k+:3]; y2=v2; end logic [2:0][7:0] v2;
always_comb begin e2=a; e2[23:21]=b[2:0]; e2[15:13]=b[5:3]; e2[7:5]=b[8:6]; end
endmodule
