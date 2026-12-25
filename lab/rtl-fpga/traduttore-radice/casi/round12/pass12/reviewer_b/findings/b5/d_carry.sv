//T d_carry
module d_carry(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire [8:0] c; assign c[0]=s; genvar k; generate for (k=0;k<8;k=k+1) begin assign y[k]=a[k]^b[k]^c[k]; assign c[k+1]=(a[k]&b[k])|(c[k]&(a[k]^b[k])); end endgenerate assign z=c;
endmodule
