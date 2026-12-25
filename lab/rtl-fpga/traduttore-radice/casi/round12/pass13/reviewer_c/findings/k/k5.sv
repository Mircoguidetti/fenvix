module k5(input clk, input [3:0] a, output logic [3:0] q);
  wire [7:0] w = '0; logic [3:0] r = 4'd3; reg [3:0] s = 0; always @(posedge clk) begin r <= r + a; s <= s + r; q <= s ^ w[3:0]; end
endmodule
