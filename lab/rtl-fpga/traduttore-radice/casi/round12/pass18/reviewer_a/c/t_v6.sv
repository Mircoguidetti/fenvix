module t_v6(input clk, input signed [3:0] a, input [3:0] b, output reg [15:0] y, z, w);
  function signed [7:0] f(input signed [7:0] v); return v; endfunction
  always_comb begin y = f(a); z = f(b) + 16'd0; w = f(a + b); end
endmodule
