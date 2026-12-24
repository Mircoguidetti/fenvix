module m5(input clk, input a, b, c, output logic [1:0] y);
  always_comb begin : o y = 0; if (a) begin if (c) begin y = 3; disable o; end end if (b) y = 1; end
endmodule
