module C1(input clk, input a, b, input [7:0] x, y, output [7:0] q0, q1);
  reg [7:0] m [0:1];
  always_ff @(posedge clk) begin : blk
    if (a) disable blk;
    if (b) begin m[0] <= x; disable blk; end
    m[0] <= y;
  end
  assign q0 = m[0]; assign q1 = 0;
endmodule
