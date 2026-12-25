module rf_generate_case(input clk, input [7:0] a, output [7:0] q);
  for (genvar i = 0; i < 8; i++) begin : g case (i % 3) 0: assign q[i] = a[7 - i]; 1: begin : h wire w = a[i] ^ a[0]; assign q[i] = w; end default: assign q[i] = g[i - 1].h.w; endcase end
endmodule
