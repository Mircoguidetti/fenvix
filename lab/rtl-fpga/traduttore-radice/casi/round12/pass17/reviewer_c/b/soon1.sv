module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n [4];
 always_comb begin n[0]=a; n[1]=b; if (c) n[0]=b; if (c) n[1]=a; n[0]=n[0]^1; y = n[3]; n[2]=a; n[3]=a+b; end
 assign z = n[3];
endmodule
