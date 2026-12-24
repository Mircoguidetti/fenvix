module l5(input clk, input [3:0] d, input [1:0] i, input rst, output [15:0] o);
  logic [3:0] m[4];
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (rst) m[g] = 0; else if (i == g) m[g] = d;
  end
  assign o = {m[0],m[1],m[2],m[3]};
endmodule
