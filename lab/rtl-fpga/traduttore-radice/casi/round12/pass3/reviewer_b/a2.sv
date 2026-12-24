module a2(input clk, input ld, input [2:0] n, input [7:0] d, input [2:0] a, output reg [7:0] y [0:7]);
  reg [7:0] z [0:7]; integer i;
  always @(posedge clk) begin z <= y; if (ld) y[a] <= d; else begin y <= z; for (i = 0; i < n; i = i + 1) y[(i + a) % 8] <= y[i] + d; end end
endmodule
