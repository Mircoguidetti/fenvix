//T d_ctrig
module d_ctrig(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [15:0] t[0:255]; initial for (int k=0;k<256;k++) t[k]=k*k; assign z=t[a]; assign y=t[b]>>8;
endmodule
