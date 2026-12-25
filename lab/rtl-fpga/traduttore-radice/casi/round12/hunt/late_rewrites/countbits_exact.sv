module countbits_exact(input clk, input [95:0] a, output [31:0] q, r); assign q = $countbits(a, '1); assign r = $countbits(a, '0); endmodule
