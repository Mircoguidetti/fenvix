module t(input clk, input [7:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] f(input int n, input [7:0] x); logic [7:0] l [2]; l[0] = x; l[1] = x + 1; if (n == 0) return l[x[0]]; l[n&1] = f(n-1, l[1]); return l[0] ^ l[1]; endfunction
 always_ff @(posedge clk) y <= f(3, a); 
 function automatic logic [1:0][7:0] g(input int n, input [1:0][7:0] p); if (n == 0) return p; p[n[0]][3:0] = p[~n[0]][7:4]; return g(n-1, {p[0], p[1]}); endfunction
 always_ff @(posedge clk) z <= 8'(g(3, {a, ~a}) >> a[2:0]);
endmodule
