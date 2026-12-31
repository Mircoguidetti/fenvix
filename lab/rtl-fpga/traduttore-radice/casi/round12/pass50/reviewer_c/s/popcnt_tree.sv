
module popcnt_tree (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic [4:0] pc(input logic [15:0] x); logic [4:0] s [31]; for (int i = 0; i < 16; i++) s[15 + i] = 5'(x[i]); for (int i = 14; i >= 0; i--) s[i] = s[2*i+1] + s[2*i+2]; return s[0]; endfunction assign y = pc(d ^ e);
endmodule
