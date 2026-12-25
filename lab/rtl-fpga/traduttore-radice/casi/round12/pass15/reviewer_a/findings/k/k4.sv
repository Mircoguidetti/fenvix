module t(input clk, input [7:0] a, b, output logic [7:0] y, l);
function automatic [7:0] f(input [7:0] x, input [1:0] n);
 logic [7:0] m[4];
 for (int q = 0; q < 4; q++) if (n >= q) m[q] = x + 8'(q);
 return m[n];
endfunction
always_comb y = f(a, b[1:0]);
always_latch if (!clk) l = f(b, a[1:0]);
endmodule
