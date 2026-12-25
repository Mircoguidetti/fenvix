module t(input clk, input [7:0] a, b, input [2:0] c, output logic [7:0] y, l);
function automatic [7:0] f(input [7:0] x, input [2:0] n);
 logic [7:0] m;
 for (int q = 0; q < 4; q++) begin if (q == n) break; m[q] = x[q] ^ n[0]; end
 return m;
endfunction
always_comb y = f(a, c);
always_latch if (!clk) l = f(b, c);
endmodule
