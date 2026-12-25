//T d_for2
module d_for2(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb begin y=0; for (int p=0,q=7;p<8;p++,q--) y[p]=a[q]; z=0; begin int k; k=0; do begin z+=a; k++; end while(k<3); repeat(2) z=z<<1; end end
endmodule
