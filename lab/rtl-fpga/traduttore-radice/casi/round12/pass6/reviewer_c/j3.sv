module j3(input clk, input [7:0] a, input e, input [1:0] i, output logic [7:0] y, output logic [7:0] z);
  // clocked: own part with = , the rest by another with =, read as a whole
  logic [15:0] t; logic [7:0] c;
  always_ff @(posedge clk) begin t[7:0] = a + c; c = t[15:8]; y <= t[i*4 +: 8]; end
  always_ff @(posedge clk) begin if (e) t[15:8] = t[7:0] ^ a; end
  assign z = c;
endmodule
