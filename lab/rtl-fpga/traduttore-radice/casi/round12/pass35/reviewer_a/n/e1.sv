module t(input [31:0] w, output reg [4:0] n); always_comb begin n=0; for(int i=31;i>=0;i--) if(w[i -: 1]) n=i; end endmodule
