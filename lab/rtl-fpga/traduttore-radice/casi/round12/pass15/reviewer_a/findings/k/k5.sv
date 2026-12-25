module t(input clk, input [7:0] a, b, output logic [7:0] y, l);
function automatic [7:0] f(input [7:0] x, input [1:0] n);
 logic [7:0] m;
 if (n != 0) m = x + 8'(n);
 return n == 0 ? x : m;
endfunction
always_comb y = f(a, b[1:0]);
always_latch if (!clk) l = f(b, a[1:0]);
endmodule
