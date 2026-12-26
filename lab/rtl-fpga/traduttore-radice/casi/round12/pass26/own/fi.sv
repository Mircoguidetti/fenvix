module fi(input clk, input [7:0] c, output logic [7:0] y, z, w, v);
function automatic logic [7:0] f(input logic [7:0] c); logic [7:0][3:0] x; logic [7:0] r; x = '0;
 for (int n = 0; n < 8; n++) x[n] = {3'd0, c[n]}; for (int n = 0; n < 8; n++) r[n] = |x[n]; return r; endfunction
function automatic logic [7:0] g(input logic [7:0] c); logic [7:0] r; r = c;
 for (int s = 0; s < 3; s++) for (int n = 0; n < (1 << (2 - s)); n++) r[n] = r[2*n] | r[2*n+1]; return r; endfunction
function automatic logic [7:0] h(input logic [7:0] c); logic [7:0][3:0] r; r = {4{c}};
 for (int s = 0; s < 3; s++) for (int n = 0; n < (1 << (2 - s)); n++) r[n] = r[2*n] | r[2*n+1]; return r[1:0]; endfunction
logic [7:0] t; always_comb begin t = c; for (int s = 0; s < 3; s++) for (int n = 0; n < (1 << (2 - s)); n++) t[n] = t[2*n] | t[2*n+1]; end
assign y = f(c), z = g(c), w = h(c), v = t; endmodule
