module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g [2];
 function automatic logic [7:0] f(input [7:0] x); g[x[0]] = g[x[0]] + x; return x ^ 8'h55; endfunction
 always_ff @(posedge clk) y <= '{g[0] + f(a), 8'(f(b) - g[1])};
 assign z = g[0]^g[1];
endmodule
