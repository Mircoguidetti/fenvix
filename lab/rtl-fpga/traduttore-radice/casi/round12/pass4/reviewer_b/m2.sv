module m2(input clk, input [3:0][7:0] d, output logic [3:0][7:0] o);
  for (genvar g=0;g<4;g++) begin: b always @(posedge clk) o[g] = d[g] + o[g]; end
endmodule
