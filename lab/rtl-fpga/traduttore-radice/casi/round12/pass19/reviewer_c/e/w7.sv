module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [15:0] cfg = 16'h1234;
  always_ff @(posedge clk) case (cfg[12 +: 8]) 8'h01: q <= d; default: q <= q + 1; endcase
endmodule
