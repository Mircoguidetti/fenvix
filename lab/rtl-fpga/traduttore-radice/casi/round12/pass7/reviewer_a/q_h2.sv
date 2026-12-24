module t(input clk, input [7:0] a, b, output logic [7:0] y0, y1, z);
 logic [7:0] m [2]; logic [7:0] g;
 function automatic logic [7:0] f(input int n, input [7:0] x); if (n == 0) return x ^ 8'h55; g = g + x; return f(n-1, x); endfunction
 always_comb begin g = a; m = '{b, f(1, b) - (f(2, a) ^ g)}; end
 assign y0 = m[0], y1 = m[1], z = g;
endmodule
