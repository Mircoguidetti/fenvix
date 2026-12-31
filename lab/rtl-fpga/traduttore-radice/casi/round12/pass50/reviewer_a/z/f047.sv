module t(input clk, input [7:0] a, output logic [7:0] y);
 function int fact(int n); return n <= 1 ? 1 : n * fact(n-1); endfunction localparam F = fact(5); assign y = a + 8'(F);
endmodule
