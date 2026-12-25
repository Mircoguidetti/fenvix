//T d_mem2d
module d_mem2d(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] m[4][4]; always_ff @(posedge clk) if (s) m[a[1:0]][a[3:2]]<=b; assign y=m[b[1:0]][b[3:2]]; assign z={m[0][1],m[3][i[1:0]]};
endmodule
