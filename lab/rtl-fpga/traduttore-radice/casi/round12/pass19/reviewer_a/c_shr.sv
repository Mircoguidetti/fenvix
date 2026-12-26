module c_shr(input clk, input signed [3:0] x, input [3:0] u, output logic a, b);
  always_comb case (x >>> 1) inside 7, u: a = 1; default: a = 0; endcase
  assign b = ((x >>> 1) == 7) || ((x >>> 1) == u);
endmodule
