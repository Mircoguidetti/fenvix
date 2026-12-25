module g5(input clk, input [1023:0] x, input [255:0] a, b, output logic [10:0] c, output logic [255:0] p, output logic [8:0] lz, output logic [255:0] sum); // popcount, prefix, lead
 always_comb begin c=0; for (int i=0;i<1024;i++) c+=x[i]; end always_comb begin automatic logic s=0; for (int i=0;i<256;i++) begin p[i]=s; s|=a[i]; end end
 always_comb begin automatic logic done=0; lz=0; for (int i=255;i>=0;i--) begin if (a[i]) done=1; if (!done) lz++; end end
 always_comb begin automatic logic cy=0; for (int i=0;i<256;i++) begin sum[i]=a[i]^b[i]^cy; cy=(a[i]&b[i])|(cy&(a[i]^b[i])); end end endmodule
