module q3(input clk, output logic [10:0] c, input [1023:0] v);
 always_comb begin c = 0; for (int i = 0; i < 1024; i++) c = c + 11'(v[i]); end
endmodule
