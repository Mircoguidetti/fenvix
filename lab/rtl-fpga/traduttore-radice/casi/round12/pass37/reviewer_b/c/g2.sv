module g2(input clk,input [2:0] a,b,input [7:0] d,input [1:0] k,output logic [7:0] q,output logic [7:0] r[8],output logic [7:0] t);
 logic [7:0] m[8]; always_ff @(posedge clk) begin case(k) 0:m[a]<=d; 1:m[b]<=~d; 2:begin m[a][3:0]<=d[3:0]; m[b][7:4]<=d[7:4]; end default:for(int i=1;i<7;i++) m[i]<=m[i+1]; endcase q<=m[b]; end assign r=m;
 always_comb begin t='x; if(k==0) t=d; else if(k==1) t=m[a]; else t=m[b]^d; end
endmodule
