module s4(input clk, input [5:0] wa, ra, input [31:0] d, input we, output logic [31:0] q);
  logic [31:1] m [0:63];
  always_latch if (!clk) for (int i = 0; we < 64; i++) if (we && wa == i) m[i] = d;
  assign q = m[ra];
endmodule
