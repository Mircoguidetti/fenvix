// e7 translate off
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = a;
// synopsys translate_off
g = 0;
// synopsys translate_on
end assign h = a; endmodule
