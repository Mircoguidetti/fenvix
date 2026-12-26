
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] x); for (int i = 0; i < 8; i++) if (x[i]) return i; return 8'hff; endfunction assign o = f(a); assign e = a[0] ? 0 : a[1] ? 1 : a[2] ? 2 : a[3] ? 3 : a[4] ? 4 : a[5] ? 5 : a[6] ? 6 : a[7] ? 7 : 255;
endmodule
