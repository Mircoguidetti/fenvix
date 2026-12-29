module b2(input clk, input we, input [31:0] key, input [15:0] addr, input [7:0] d, output [7:0] y);
reg [7:0] lock, a;
always @(posedge clk) begin a <= d;
  if (we && addr == 16'h1003 && key == 32'hdeadbeef) lock <= d; end
assign y = lock ^ a;
endmodule
