module q(input clk, input we, output [7:0] o);
  logic [1:0][3:0] s;
  always @(posedge clk) if (we) s <= 8'h63;
  assign o = s;
endmodule
