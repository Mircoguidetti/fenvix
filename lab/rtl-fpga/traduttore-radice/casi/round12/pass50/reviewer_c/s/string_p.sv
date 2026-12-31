
module string_p (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
parameter string M = "FAST"; if (M == "FAST") assign y = d; else assign y = e;
endmodule
