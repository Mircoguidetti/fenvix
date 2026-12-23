module x_parameter_relational(input clk, input s, output reg [7:0] q);
  localparam [2:0] P0 = byte'(!(('1 < 8'b11x10x10)));
  localparam [1:0] P2 = (P0 && 8'sh73);
  always @(posedge clk) q <= s ? ~^(P2) : 8'd3;
endmodule
