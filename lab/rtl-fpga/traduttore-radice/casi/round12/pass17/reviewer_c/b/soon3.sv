module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n [2];
 always_comb begin y = n[1]; n[0]=a; n[1]=b; end
 assign z = n[0];
endmodule
