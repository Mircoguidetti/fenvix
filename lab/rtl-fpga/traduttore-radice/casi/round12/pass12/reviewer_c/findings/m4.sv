module m4(input clk, input we, input [15:0] a, input [31:0] d, output logic [31:0] q);
  logic [7:0] m0 [65536], m1 [65536], m2[65536], m3[65536];
  initial for (int i = 0; i < 65536; i++) begin m0[i] = 0; m1[i] = 0; m2[i] = 0; m3[i] = 0; end
  always_ff @(posedge clk) begin if (we) begin m0[a] <= d[7:0]; m1[a] <= d[15:8]; m2[a] <= d[23:16]; m3[a] <= d[31:24]; end q <= {m3[a], m2[a], m1[a], m0[a]}; end
endmodule
