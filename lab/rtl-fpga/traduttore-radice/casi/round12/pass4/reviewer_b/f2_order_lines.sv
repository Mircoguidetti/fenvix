module f2_order_lines(input clk, clk2, input [3:0] d, output reg [3:0] x, output [7:0] o);
  logic [3:0] p [2]; logic dv=0; always @(posedge clk) dv <= ~dv; wire [1:0] ck = {dv,clk2};
  always @(posedge clk2) x <= p[0];
  always @(posedge ck[0]) p[0] = d + 4'(0);
  always @(posedge ck[1]) p[1] = d + 4'(1);
  assign o={p[1],p[0]};
endmodule
