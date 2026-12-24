module r7_ricorsione(input clk, input [2:0] a, input [7:0] b, output logic [7:0] y, z);
 function automatic logic [7:0] fact(input logic [2:0] n, input logic [7:0] k); if (n < 2) return k; return 8'(n) * fact(n-1, k); endfunction
 always_ff @(posedge clk) y <= fact(a, b); assign z = fact(3'd4, b);
endmodule
