module m(input clk, input en = 1, input d, output logic q);
  logic l; always_latch if (en) l = d;
  always_ff @(posedge clk) q <= l;
endmodule
module t(input clk, input en, d, output q);
  m u(.clk(clk), .en(en & 0), .q(q), .d(1'b1));
endmodule
