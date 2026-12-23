module q(input clk, input we, input [3:0] a, output reg [7:0] o);
  localparam [95:0] P = "ab//c/*d*/\"e"; reg [3:0] h;
  always @(posedge clk) begin if (we) h <= 4'd6; o <= P[a*8 +: 8] ^ h; end
endmodule
