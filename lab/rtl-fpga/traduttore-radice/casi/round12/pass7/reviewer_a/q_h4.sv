module t(input clk, input [7:0] a, output logic [7:0] y, z);
 function logic [7:0] f(input int n, input [7:0] x); logic [7:0] l; l = x + n; if (n > 0) f = f(n-1, x + 8'd3) ^ l; else f = l; endfunction
 always_ff @(posedge clk) y <= f(3, a); 
 function automatic logic [7:0] g(input int n); static logic [7:0] s = 8'd1; if (n == 0) return s; s = s + a; return g(n-1) + s; endfunction
 always_ff @(posedge clk) z <= g(2);
endmodule
