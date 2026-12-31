
module unique_if (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb unique if (a == 0) y = d; else if (a == 1) y = e; else if (a > 1) y = d ^ e;
endmodule
