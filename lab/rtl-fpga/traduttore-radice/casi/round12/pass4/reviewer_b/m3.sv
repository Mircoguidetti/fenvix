module m3(input clk, input [1:0][7:0] d, output [15:0] o2);
  logic [7:0] p [2]; always @(posedge clk) p[0] = d[0]; 
  always @(posedge clk) p[1] = d[1]; assign o2 = {p[1],p[0]};
endmodule
