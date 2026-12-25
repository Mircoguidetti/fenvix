module t_v3(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  always_comb begin y = signed'(b); z = 6'(a); w = unsigned'(a); k = byte'(a) + 1; end
endmodule
