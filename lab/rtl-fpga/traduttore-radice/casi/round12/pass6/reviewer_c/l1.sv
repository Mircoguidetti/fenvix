module l1(input clk, input [3:0] d, input [2:0] i, input en, output [7:0] o, output reg [7:0] q);
  logic [7:0] v; 
  always @(posedge clk) if (en) v[{1'b0,i[1:0]}] = d[0];
  always @(posedge clk) if (d[1]) v[{1'b1,i[1:0]}] = d[2];
  always @(posedge clk) q <= v;
  assign o = ~v;
endmodule
