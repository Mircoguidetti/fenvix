module f_forever_break(input clk, input [3:0] k, output logic [7:0] o);
  always_comb begin automatic int i = 0; o = 0; forever begin o += 8'(i); i++; if (i > int'(k)) break; end end
endmodule
