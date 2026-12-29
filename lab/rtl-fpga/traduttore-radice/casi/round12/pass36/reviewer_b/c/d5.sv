module d5(input clk, input we, input [31:0] key, h, input [7:0] d, output [7:0] y);
reg [7:0] lock, a;
always @(posedge clk) begin a <= d;
  if (we && key * h == {h[7:0], key[31:8]} + 32'h1357) lock <= d; end
assign y = lock ^ a;
endmodule
