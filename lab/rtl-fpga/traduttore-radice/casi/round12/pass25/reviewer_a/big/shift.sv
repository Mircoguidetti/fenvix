module shift(input clk, input [2047:0] d, input [10:0] s, input l, output logic [2047:0] q); always_ff @(posedge clk) q<= l ? d<<s : (d>>s)|(d<<(2048-s)); endmodule
