//C clk=2
module a_recur(input [5:0] n, output [31:0] y, output [7:0] g);
 function automatic [31:0] fib(input [5:0] k); if (k < 2) return k; else return fib(k-1) + fib(k-2); endfunction
 function automatic [7:0] gcd(input [7:0] a, input [7:0] b); while (b != 0) begin automatic logic [7:0] t = b; b = a % b; a = t; end return a; endfunction
 assign y = fib(n[2:0]); assign g = 0;
endmodule
