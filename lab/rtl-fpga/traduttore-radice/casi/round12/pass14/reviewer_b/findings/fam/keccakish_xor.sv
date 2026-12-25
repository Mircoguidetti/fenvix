module t_keccakish_xor(input clk,input ld,input [199:0] d,output logic [199:0] s);
logic [199:0] x; always_comb begin x=s; for(int r=0;r<4;r++) begin automatic logic [199:0] y=x; for(int i=0;i<200;i++) x[i]=y[i]^(~y[(i*7+1)%200]&y[(i*3+2)%200])^y[(i+63)%200]; end end always_ff @(posedge clk) s<=ld?d:x;
endmodule
