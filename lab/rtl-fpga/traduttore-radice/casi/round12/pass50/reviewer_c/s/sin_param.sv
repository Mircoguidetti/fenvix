
module sin_param (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
localparam real PI = 3.14159265; typedef logic signed [15:0] t8 [8]; function automatic t8 mk(); for (int i = 0; i < 8; i++) mk[i] = 16'(int'(1000.0 * $cos(2.0 * PI * i / 8.0))); endfunction localparam t8 T = mk(); always_ff @(posedge clk) y <= T[a];
endmodule
