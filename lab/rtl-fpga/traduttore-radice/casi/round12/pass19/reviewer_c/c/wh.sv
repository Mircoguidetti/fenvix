module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] n = 6'h02;
  always_comb begin q = d; repeat (n[8:4]) q = q + 1; end
endmodule
