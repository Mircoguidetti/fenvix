module fj(input clk, input [7:0][3:0] c, output logic [7:0][3:0] y, z);
function automatic logic [7:0][3:0] f(input logic [7:0][3:0] c); logic [7:0][3:0] x; logic [3:0] t; x = c;
 for (int i = 0; i < 7; i++) for (int j = i + 1; j < 8; j++) if (x[j] < x[i]) begin t = x[i]; x[i] = x[j]; x[j] = t; end return x; endfunction
function automatic logic [7:0][3:0] g(input logic [7:0][3:0] c); logic [7:0][3:0] x; logic [3:0] t; x = c;
 for (int i = 7; i > 0; i--) for (int j = 0; j < i; j++) if (x[j] < x[j+1]) begin t = x[j+1]; x[j+1] = x[j]; x[j] = t; end return x; endfunction
assign y = f(c), z = g(c); endmodule
