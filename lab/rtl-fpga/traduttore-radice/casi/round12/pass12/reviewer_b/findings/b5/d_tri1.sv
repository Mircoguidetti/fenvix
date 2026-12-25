//T d_tri1
module d_tri1(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
tri1 t; tri0 u; supply1 v; assign y={t,u,v,5'b0}; assign z=0;
endmodule
