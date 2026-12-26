module c2(input clk, input [7:0] x, input [7:0] y, input [249:0] v, output reg [1:0] q);
  always @(posedge clk) begin
    q <= 2'b0;
    if ({x, y, x} > 24'd6) q <= v[8'(x - 8'd7) +: 2];
  end
endmodule
