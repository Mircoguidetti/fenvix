module c3(input clk, input [7:0] x, input [7:0] y, input [62:0] v, output reg [1:0] q);
  always @(posedge clk) begin
    q <= 2'b0;
    if ({x[5:0], y, x[5:0]} > 20'd1) q <= v[6'(x[5:0] - 6'd2) +: 2];
  end
endmodule
