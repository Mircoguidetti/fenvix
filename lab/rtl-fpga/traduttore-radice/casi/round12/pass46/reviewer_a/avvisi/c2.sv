module c2(input clk, input [5:0] n, input d, output logic [7:0] m);
 function automatic int width(int n); return n > 1 ? $clog2(n) : 1; endfunction
 always_ff @(posedge clk) m[width(9)'(n)] <= d;
endmodule
