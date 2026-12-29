// variable-part select writes across a 576 bit accumulation buffer; offsets not power of 2; overlapping windows
module f3(input clk,input [4:0] p,input we,input [35:0] d,output logic [575:0] b,output logic [35:0] o,output logic [2:0][11:0] t);
 always_ff @(posedge clk) begin if(we&&p<16) b[p*36+:36]<=d; if(we&&p==17) b<={b[539:0],d}; o<=b[p[3:0]*36+:36]; end
 always_comb for(int i=0;i<3;i++) t[i]=b[(p[3:0]*36+i*12)+:12]^o[12*i+:12];
endmodule
