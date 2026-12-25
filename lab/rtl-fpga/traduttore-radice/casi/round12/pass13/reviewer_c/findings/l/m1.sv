module m1 #(parameter LOW = 0)(input clk, input [7:0] a, output logic [7:0] q);
  wire act_low = LOW; wire act_high = ~act_low;   // polarity of the reset value
  initial q = act_high ? 8'h00 : 8'hff;
  always_ff @(posedge clk) q <= q + a;
endmodule
