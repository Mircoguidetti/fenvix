module b4(input clk, input we, input [31:0] key, input [15:0] addr, input [7:0] d, output [31:0] y);
reg [31:0] r;
always @(posedge clk) if (we) begin 
  if (addr == 16'h1000) r[7:0] <= d;
  if (addr == 16'h1001) r[15:8] <= d;
  if (addr == 16'h1002) r[23:16] <= d;
  if (addr == 16'h1003 && key == 32'hdeadbeef) r[31:24] <= d; end
assign y = r;
endmodule
