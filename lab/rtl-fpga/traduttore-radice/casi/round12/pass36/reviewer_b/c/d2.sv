module d2(input clk, input we, input [31:0] key, h, input [15:0] addr, input [7:0] d, output [7:0] y);
reg [7:0] lock, a;
always @(posedge clk) begin a <= d;
  if (we && addr == 16'h1003 && key == (h ^ {h[15:0], h[31:16]}) + 32'h1357) lock <= d; end
assign y = lock ^ a;
endmodule
