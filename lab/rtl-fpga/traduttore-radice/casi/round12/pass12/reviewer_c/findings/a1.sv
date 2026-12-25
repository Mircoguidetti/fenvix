module a1(input clk, input a, b, output logic y, output logic [31:0] z);
  // with -O0 a loop that never settles?
  logic q;
  always_comb begin q = 1'b0; if (a & ~a) q = ~q; end
  assign y = q ^ b;
endmodule
