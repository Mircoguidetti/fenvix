module n63 (input logic clk, input logic [1:0] b, c, input logic [3:0][3:0][1:0][5:0] u, output logic [5:0] z);
always_ff @(posedge clk) z <= (b < 2) ? u[1][2][b] : '1;
endmodule
