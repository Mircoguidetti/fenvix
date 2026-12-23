module q(input clk, input [2:0] s, input [3:0] a, input [3:0] b, output reg [3:0] o);
  logic [3:0] t;
  always_comb begin t = 4'd0; priority case (1'b1) s[0]: t = a; s[1]: t = b; endcase end
  always @(posedge clk) o <= t;
endmodule
