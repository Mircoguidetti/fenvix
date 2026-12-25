module gb1(input clk, input [15:0] a, input [3:0] n, output logic [4:0] lz, output logic [15:0] r, m, output logic [3:0] f);
 function automatic [4:0] clz(input [15:0] x); for (int i = 15; i >= 0; i--) if (x[i]) return 15 - i; return 16; endfunction assign lz = clz(a); assign r = (a << n) | (a >> (16 - n)); assign m = ~(16'hffff << n); always_comb begin f = 0; while (f < 15 && !a[f]) f++; end
endmodule
