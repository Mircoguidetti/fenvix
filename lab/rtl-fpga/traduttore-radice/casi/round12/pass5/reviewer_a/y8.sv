module y8(input clk, input [1:0] we, input [1:0] ix, input [7:0] tag, input [3:0] be, output [7:0] o);
  logic [7:0] tags [2][4]; 
  for (genvar g=0; g<2; g++) always_ff @(posedge clk) if (we[g]) tags[g][ix] <= tag;
  assign o = tags[0][ix] ^ tags[1][ix];
endmodule
