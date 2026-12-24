module s3(input clk, input [127:0] v, output logic [6:0] idx, output logic any);
  always_comb begin idx = 0; any = 0; for (int i = 0; i < 128; i++) if (v[i] && !any) begin idx = i[6:0]; any = 1; end end
endmodule
