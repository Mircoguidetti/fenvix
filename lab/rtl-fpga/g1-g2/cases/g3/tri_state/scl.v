module scl_o(input clk, input go, output scl, output reg busy);
  reg [2:0] c = 0; reg low = 0; initial busy = 0;
  always @(posedge clk) begin busy <= go; if (go) c <= c + 1; low <= c[1]; end
  assign scl = low ? 1'b0 : 1'bz;
endmodule
