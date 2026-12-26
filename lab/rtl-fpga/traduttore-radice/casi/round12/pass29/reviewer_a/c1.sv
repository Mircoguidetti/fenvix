module c1(input clk, input [7:0] x, input [7:0] y, input [250:0] v, output reg q, output reg [1:0] p);
  always @(posedge clk) begin
    q <= 1'b0; p <= 2'b0;
    if ({x, y, x} >= 24'd5) begin q <= v[x - 8'd5]; end
    if ({x, y, x} >= 24'd6) begin p <= v[8'(x - 8'd6) +: 2]; end
  end
endmodule
