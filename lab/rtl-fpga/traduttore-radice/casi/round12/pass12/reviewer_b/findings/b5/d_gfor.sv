//T d_gfor
module d_gfor(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
generate genvar k; for (k=0;k<8;k=k+1) begin:g wire c; if (k==0) assign c=a[0]; else assign c=g[k-1].c^a[k]; assign y[k]=c; end endgenerate assign z=0;
endmodule
