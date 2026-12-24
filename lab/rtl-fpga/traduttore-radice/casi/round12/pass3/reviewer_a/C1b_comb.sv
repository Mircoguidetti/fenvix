module C1b(input clk, input a, b, input [7:0] x, y, output logic [7:0] q0, q1);
  logic [7:0] m [0:1];
  always_comb begin : blk
    m[0] = 8'h11; m[1] = 8'h22;
    if (a) disable blk;
    if (b) begin m[0] = x; disable blk; end
    m[0] = y;
  end
  assign q0 = m[0]; assign q1 = m[1];
endmodule
