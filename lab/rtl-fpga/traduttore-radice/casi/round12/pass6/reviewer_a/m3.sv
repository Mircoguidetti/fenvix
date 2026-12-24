module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y);
 function automatic logic [7:0] f(input int n); if (n == 0) f = b; else f = f(n-1) + b; endfunction
 always_ff @(posedge clk) y <= f(2) ^ a;
endmodule
