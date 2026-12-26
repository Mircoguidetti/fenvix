module x5(input clk, input [7:0] d, output logic [7:0] o, output e1);
function automatic void sp(input logic [7:0] x, output logic [3:0] h, l); h = x[7:4]; l = x[3:0]; endfunction
function automatic logic [7:0] sw(input logic [7:0] x); logic [3:0] a, b; sp(x, a, b); return {b, a}; endfunction
localparam logic [7:0] K = sw(8'h3c); assign e1 = K != 8'hc3; always_comb o = sw(d); endmodule
