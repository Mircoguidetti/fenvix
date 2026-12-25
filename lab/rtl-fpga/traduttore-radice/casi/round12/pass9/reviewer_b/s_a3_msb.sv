module t(input clk, input [2:0] be, input [1:0] row, input [23:0] d, output [95:0] q);
  logic [95:0] mem; assign q = mem;
  for (genvar b = 0; b < 3; b++) begin : lane
    always_ff @(posedge clk) if (be[b]) mem[row*24 + 8*b + 7 -: 8] <= d[8*b +: 8];
  end
endmodule
