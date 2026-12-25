module p4(input clk, input [9:0] x, input st, output logic signed [23:0] re, im, output logic signed [15:0] s, c); // cordic comb 24 stages + pipeline FFT-ish
 logic signed [23:0] a [25], b [25]; logic signed [23:0] z [25]; function automatic signed [23:0] at(int i); return 24'(2**21 >> i); endfunction
 always_comb begin a[0]=24'sd1000000; b[0]=0; z[0]={{4{x[9]}},x,10'd0}; for (int i=0;i<24;i++) if (z[i]>=0) begin a[i+1]=a[i]-(b[i]>>>i); b[i+1]=b[i]+(a[i]>>>i); z[i+1]=z[i]-at(i); end else begin a[i+1]=a[i]+(b[i]>>>i); b[i+1]=b[i]-(a[i]>>>i); z[i+1]=z[i]+at(i); end end
 always_ff @(posedge clk) begin re<= st?0:re+a[24]; im<= st?0:im+b[24]; s<=16'(b[24]>>>8); c<=16'(a[24]>>>8); end endmodule
