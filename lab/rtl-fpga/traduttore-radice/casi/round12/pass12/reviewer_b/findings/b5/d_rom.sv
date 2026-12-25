//T d_rom
module d_rom(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
localparam logic [7:0] T[16]='{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}; assign y=T[a[3:0]]; localparam logic [15:0][3:0] U=64'h0123456789abcdef; assign z=U[a[3:0]]*U[b[3:0]];
endmodule
