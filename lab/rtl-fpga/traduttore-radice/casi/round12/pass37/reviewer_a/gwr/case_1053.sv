module case_1053(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [7:0] a,b, input logic c0,c1,c2,clk, output logic [7:0] o1, output logic [7:0] o2, output logic [0:0] o3,o4);
 logic [7:0] v; logic [1:0][3:0][0:0] t; logic [0:0] m [2][4];
 always_comb begin v='0; t='0; m='{default:'0};
 t[1][0] = 1'(a+b);
 for(int k=0;k<4;k++) t[0][k] = 1'(b>>k)^1'(t[(i0%2)][3-k]);
 if(v[0]) begin if(c2) begin m[(i0%2)][(i1%4)] = 1'(a+b);
 for(int k=0;k<2;k++) m[k][(i1%4)] = 1'(a>>k); end
 v[1+:6] = b[6]; end else begin t[(i2%2)][(i0%4)] = 1'(^v | 1'(t[1][1])); end
 v[6+:1] = 1'(c0^c1 ^ 1'(v));
 m[(i1%2)][(i0%4)] = c0^c1;
 for(int j=0;j<8;j++) if(b[j]) v[j] = a[(j+3)%8]&c1; end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i1%2)][(i1%4)];
endmodule
