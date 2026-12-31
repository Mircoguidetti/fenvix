//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic [3:0] f(input [7:0] x); for (int i = 0; i < 8; i++) if (x[i]) return 4'(i); return 4'd8; endfunction assign y = f(a); assign z = 0;
endmodule
