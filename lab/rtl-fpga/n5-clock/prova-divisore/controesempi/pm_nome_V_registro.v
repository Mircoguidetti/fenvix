module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] __Vk;
  reg [7:0] d;
  always @(posedge clka) begin if (we) __Vk <= 4'd6; d <= a; end
  assign o0 = {4'd0, __Vk};
  assign o1 = d;
endmodule
