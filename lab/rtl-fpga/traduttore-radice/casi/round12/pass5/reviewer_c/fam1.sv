module fam1(input clk, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] s, s_1, output logic [7:0] c);
  always @(posedge clk) begin s_1 <= e ^ c; s = d + c; end
  always @(posedge clk) begin q <= s; c = e; end
endmodule
