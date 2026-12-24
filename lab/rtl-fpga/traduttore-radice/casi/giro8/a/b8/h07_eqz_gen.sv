module c(input a, output y); assign y = (a === 1'bz) ? 1'b1 : a; endmodule
module h07_eqz_gen(input clk, input a, output reg q); wire y; c u(a, y); always @(posedge clk) q <= y; endmodule
