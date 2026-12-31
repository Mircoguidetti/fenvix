
module sel_const_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic int o(input int k); return k * 3; endfunction for (genvar i = 0; i < 5; i++) assign y[o(i) +: 3] = d[o(4 - i) +: 3]; assign y[15] = 0;
endmodule
