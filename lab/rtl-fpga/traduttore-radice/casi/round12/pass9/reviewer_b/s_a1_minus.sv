// 4 rows of 3 bytes in one vector, a process for each byte: [last -: width]
module t(input clk, input [2:0] be, input [1:0] row, input [23:0] d, output [95:0] q);
  logic [95:0] mem; assign q = mem;
  for (genvar b = 0; b < 3; b++) begin : lane
    always_ff @(posedge clk) if (be[b]) mem[(row*3 + b + 1)*8 - 1 -: 8] <= d[8*b +: 8];
  end
endmodule
