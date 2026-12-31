
module sin_table (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic [15:0] s(input int i); return 16'($rtoi(1000.0 * $sin(i * 0.785398))); endfunction logic [15:0] t [8]; for (genvar i = 0; i < 8; i++) assign t[i] = s(i); assign y = t[a];
endmodule
