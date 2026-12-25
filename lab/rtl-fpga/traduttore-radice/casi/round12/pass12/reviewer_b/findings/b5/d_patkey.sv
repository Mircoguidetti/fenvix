//T d_patkey
module d_patkey(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] p[8]; assign p='{0:a,3:b,default:8'h11}; assign y=p[i]; assign z={p[0],p[7]};
endmodule
