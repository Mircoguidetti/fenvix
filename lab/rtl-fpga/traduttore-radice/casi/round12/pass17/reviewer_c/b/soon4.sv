module t(input [3:0] a, b, input [1:0] i, input c, output logic [3:0] y, z);
 logic [3:0] n [2];
 always_comb begin n[0]=a; if (c) n[1]=b; y = n[1]; n[1]=a; end
 assign z = n[1];
endmodule
