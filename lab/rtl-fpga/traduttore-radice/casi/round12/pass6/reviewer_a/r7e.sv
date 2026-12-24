module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [8];
 function automatic logic [7:0] f(input int n); if (n == 0) f = m[0]; else f = f(n-1) ^ m[n]; endfunction
 always_ff @(posedge clk) begin m[a[2:0]] <= a; y <= f(7); end
endmodule
