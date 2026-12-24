module t(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] x);
 function automatic logic [7:0] f(input int n); if (n == 0) f = x; else f = f(n-1) + x; endfunction
 always_ff @(posedge clk) x <= x + a;
 always_ff @(posedge clk) y <= f(3) ^ x;
endmodule
