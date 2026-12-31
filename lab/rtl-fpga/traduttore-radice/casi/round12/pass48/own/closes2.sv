module i1(input clk, input en, input a, output logic q, output logic s);
  logic l0 = 1'd0;
  always_latch if (en ^ clk) l0 = a;
  always_ff @(posedge en) q <= l0;
  always_ff @(negedge clk) s <= l0;
endmodule
