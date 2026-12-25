//T d_mem3d
module d_mem3d(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [3:0][7:0] m[2][4]; always_ff @(posedge clk) if (s) m[a[0]][a[2:1]][a[4:3]]<=b; else m[1][a[2:1]]<={4{a}}; assign y=m[b[0]][b[2:1]][b[4:3]]; assign z=m[0][1][2:1];
endmodule
