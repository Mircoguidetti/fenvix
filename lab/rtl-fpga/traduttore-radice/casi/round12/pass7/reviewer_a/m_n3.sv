module t(input clk, input [7:0] a, b, input s, u, output logic [7:0] y);
 logic [7:0] lat [2];
 always_latch if (s) lat[0] = a;
 always_latch if (u) lat[1] = lat[0] ^ b;
 assign y = lat[1];
endmodule
