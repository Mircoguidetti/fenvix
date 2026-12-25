module t(input clk, input [2:0] be, input [1:0] row, input [23:0] d, output [95:0] q, output [95:0] r);
  logic [95:0] mem, m2; assign q = mem; assign r = m2;
  for (genvar b = 0; b < 3; b++) begin : lane
    always_ff @(posedge clk) if (be[b]) mem[95 - (row*3 + b)*8 -: 8] <= d[8*b +: 8];
    always_ff @(posedge clk) if (be[b]) m2[(3 - row)*24 + b*8 +: 8] <= d[8*b +: 8];
  end
endmodule
