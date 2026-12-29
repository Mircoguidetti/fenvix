module d3(input clk, input we, input [31:0] key, h, input [15:0] addr, input [7:0] d, input [5:0] ra, output [7:0] y);
reg [7:0] m [0:63];
always @(posedge clk) begin 
  if (we && addr[15:6] == 10'h3a1 && key == (h ^ {h[15:0], h[31:16]}) + 32'h1357) m[addr[5:0]] <= d; end
assign y = m[ra];
endmodule
