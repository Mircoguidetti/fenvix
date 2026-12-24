//C clk=2
module a_onehot(input [11:0] d, output a, output b, output [3:0] c, output [31:0] l, output [4:0] z);
 assign a = $onehot(d); assign b = $onehot0(d); assign c = $countones(d); assign l = $clog2(d); assign z = $countbits(d, '0);
endmodule
