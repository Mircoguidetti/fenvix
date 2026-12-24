//clk M2a clk=2
module M2a(input clk, input [3:0] a, output reg [3:0] y, output reg [3:0] r);
  wire bypass = 1'b1;
  always @(bypass) if (bypass) y = 4'd6; else y = a;   // same form as m2_list_on_constant.sv of round 12, but the branch that is taken is a constant
  always @(posedge clk) r <= y + a;
endmodule
