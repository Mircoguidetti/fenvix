
module gen_nested_if (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
localparam int M = 3; for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 4; j++) if (i == j) assign y[4*i+j] = d[i]; else if (i < j) assign y[4*i+j] = d[4+j] & v; else assign y[4*i+j] = e[i*M+j];
endmodule
