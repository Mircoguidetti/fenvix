module q #(parameter P=0)(input clk, input [3:0] d, output [3:0] o);
  reg [3:0] a = 0; reg drop = 1'b0; reg dn;
  always @* begin dn = drop; if (P) dn = d[0]; end
  always @(posedge clk) begin a <= d; drop <= dn; end
  assign o = a ^ {4{drop}};
endmodule
