module f_void_loop(input clk, input [7:0] d, output logic [2:0] p, output logic f);
  always_comb begin p = 0; f = 0; for (int i = 0; i < 8; i++) begin if (!d[i]) continue; p = 3'(i); f = 1; break; end end
endmodule
