module s5(input clk, input [23:0] b, input [49:0] a, output logic [49:0] x);
 logic [49:0] pp [2]; always_comb begin pp[1]='0; for (int i=0;i<12;i++) pp[1][2*i]=b[2*i]; end assign pp[0]=a; always_ff @(posedge clk) x<=pp[0]+pp[1];
endmodule
