module q12(input logic [31:0] x, output logic [4:0] n, output logic z); always_comb begin n='0; z=1; for(int i=31;i>=0;i--) if(x[i]) begin n=5'(31-i); z=0; break; end end endmodule
