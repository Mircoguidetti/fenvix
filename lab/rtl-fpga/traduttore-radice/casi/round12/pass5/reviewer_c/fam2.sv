module fam2(input clk, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] s, zz, output logic [7:0] c);
  always @(posedge clk) begin zz <= e ^ c; s = d + c; end
  always @(posedge clk) begin q <= s; c = e; end
endmodule
