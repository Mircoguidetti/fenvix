module f_repeat(input clk, input [2:0] k, input [7:0] a, output logic [7:0] o);
  always_comb begin o = a; repeat (k) o = {o[6:0], o[7] ^ o[3]}; end
endmodule
