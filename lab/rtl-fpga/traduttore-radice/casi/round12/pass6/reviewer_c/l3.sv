module l3(input clk, input [3:0] d, input [1:0] i, input rst, output [7:0] o);
  logic [7:0] v; 
  for (genvar g=0; g<8; g++) begin : l
    always @(posedge clk or posedge rst) if (rst) v[g] = 0; else if (i == g/2) v[g] = d[g%4] ^ v[g];
  end
  assign o = ~v;
endmodule
