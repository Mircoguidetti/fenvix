// the usual memory with byte enables, one process for each byte: no two processes ever write the same bit
module m3(input clk, input [1:0] we, input [2:0] a, input [15:0] d, output reg [15:0] q);
  reg [15:0] m [0:7];
  genvar i;
  generate for (i = 0; i < 2; i = i + 1) begin : lane
    always @(posedge clk) if (we[i]) m[a][8*i +: 8] <= d[8*i +: 8];
  end endgenerate
  always @(posedge clk) q <= m[a];
endmodule
