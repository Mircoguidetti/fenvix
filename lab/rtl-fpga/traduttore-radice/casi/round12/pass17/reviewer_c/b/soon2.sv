module t(input [3:0] a, b, input [1:0] i, input c, output logic [3:0] y, z);
 logic [3:0] n [4];
 always_comb begin n[0]=a; n[0]=n[0]^b; n[1]=b; n[1]=n[1]^a; y = n[i]; n[2]=a; n[3]=a+b; end
 assign z = n[3];
endmodule
