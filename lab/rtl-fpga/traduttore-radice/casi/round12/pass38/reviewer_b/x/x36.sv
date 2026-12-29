
module x36(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
localparam logic [7:0] K [0:3] = '{8'h1, 8'h2, 8'h3, 8'h4}; function automatic logic [31:0] mk(); for (int k = 0; k < 4; k++) mk[8*k +: 8] = K[k] * 3; endfunction localparam logic [31:0] Z = mk(); assign r = Z ^ v; assign q = Z[8*i +: 8];
endmodule
