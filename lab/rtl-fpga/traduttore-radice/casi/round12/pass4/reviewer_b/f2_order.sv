module f2_order(input clk, clk2, input [3:0] d, output reg [3:0] x, output [7:0] o);
  logic [3:0] p [2]; logic dv=0; always @(posedge clk) dv <= ~dv; wire [1:0] ck = {dv,clk2};
  always @(posedge clk2) x <= p[0];
  for (genvar g=0;g<2;g++) always @(posedge ck[g]) p[g] = d + 4'(g);
  assign o={p[1],p[0]};
endmodule
