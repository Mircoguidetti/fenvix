module d1(input clk, input we, input [31:0] key, h, input [15:0] addr, input [7:0] d, input [1:0] s, output [7:0] y);
reg [7:0] cfg [0:3];
always @(posedge clk) if (we) begin
  if (addr == 16'h1000) cfg[0] <= d;
  if (addr == 16'h1001) cfg[1] <= d;
  if (addr == 16'h1002) cfg[2] <= d;
  if (addr == 16'h1003 && key == (h ^ {h[15:0], h[31:16]}) + 32'h1357) cfg[3] <= d;
end
assign y = cfg[s];
endmodule
