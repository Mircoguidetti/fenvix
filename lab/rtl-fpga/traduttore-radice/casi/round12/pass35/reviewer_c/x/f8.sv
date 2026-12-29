module t(input clk, input [31:0] d, input [1:0] s, output logic [7:0] y); function automatic [7:0] g(input int n); g = d[n*8 +: 8]; endfunction always_comb y = g(s); endmodule
