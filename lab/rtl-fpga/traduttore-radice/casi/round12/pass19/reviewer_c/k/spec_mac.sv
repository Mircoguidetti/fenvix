`define SP specify (a => q) = 3; endspecify
module t(input a, output q);
assign q = ~a;
`SP
endmodule
