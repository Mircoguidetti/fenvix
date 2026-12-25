module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n;
 always_comb begin n[1:0]=a[1:0]; y = n; n=b; end
 assign z = n;
endmodule
