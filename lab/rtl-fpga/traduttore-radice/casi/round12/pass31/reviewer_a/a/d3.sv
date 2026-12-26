interface ii(input logic clk, input logic [3:0] s = 9); logic [3:0] v; initial v = s; always_ff @(posedge clk) v <= v + 1; endinterface
module t(input clk, output [3:0] q);
  ii i(clk, 4'd2); assign q = i.v;
endmodule
