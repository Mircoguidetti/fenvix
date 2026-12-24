module n2(input clk, input a, b, c, input [7:0] p, q, output logic [1:0] y, output logic [31:0] mask);
  always_comb begin : o y = 0; if (a) begin if (c) begin y = 3; disable o; end end if (b) y = 1; end
  assign mask = (32'd0 - (p == q)) >> 8;
endmodule
