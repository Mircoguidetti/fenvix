// packed 2D: indice largo su array packed
module ix7(input clk, input [31:0] x, input [5:0] i6, input [3:0] i4, output reg [7:0] r, output reg t);
  wire [3:0][7:0] p = x;
  always @(posedge clk) begin
    r <= p[i6];
    t <= p[i4[1:0]][i6];
  end
endmodule
