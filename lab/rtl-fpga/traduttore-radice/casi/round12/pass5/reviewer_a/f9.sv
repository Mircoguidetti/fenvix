module f9(input clk, input [1:0] we, input [2:0] ix, input [7:0] d, output [63:0] o);
  logic [1:0][3:0][7:0] v;  // two ways of four bytes
  for (genvar w=0; w<2; w++) always_ff @(posedge clk) if (we[w]) v[w][ix[1:0]] <= d;
  assign o = v;
endmodule
