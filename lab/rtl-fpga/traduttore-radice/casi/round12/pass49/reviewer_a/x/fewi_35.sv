module fewi_35(input clk, input [1:0] s0, s1, input [0:0] r0, r1, input [2:0] e, input [31:0] a, b, output logic [127:0] y, output logic [31:0] z);
  logic [3:0][31:0] m [1];
  always_ff @(posedge clk) begin m[0][s0] <= a; end
  assign z = m[r1][s0];
  assign y = m[r0];
  initial begin for (int k = 0; k < 1; k++) m[k] = 0; end
endmodule
