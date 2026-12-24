module l2(input clk, input [3:0] d, input [2:0] i, input en, output [7:0] o, output reg [7:0] q);
  logic [7:0] v; 
  always @(posedge clk) begin v[3:0] = v[3:0] ^ d; if (en) v[i[1:0]] = v[1]; end
  always @(posedge clk) begin v[7:4] = v[3:0] + d; end
  always @(posedge clk) q <= v;
  assign o = ~v;
endmodule
