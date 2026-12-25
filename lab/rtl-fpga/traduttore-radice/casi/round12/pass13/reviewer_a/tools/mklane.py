import sys
for N in (500,1000,2000):
    open(f"/tmp/rev_g13_a/findings/perf/lane{N}.sv","w").write(f"""// {N} lanes, each with a counter of the ones of what it receives, and a stall that comes from all of them
module lane{N}_u(input clk, stall, input [7:0] d, output reg [7:0] q, output full);
  integer k; reg [3:0] n; wire near = q[7] & q[6]; assign full = near & d[0];
  always @(posedge clk) if (!stall) begin n = 0; for (k = 0; k < 8; k = k + 1) n = n + d[k]; q <= q + n; end
endmodule
module lane{N}(input clk, hold, input [7:0] d, output [7:0] y);
  wire [7:0] c [0:{N}]; wire [{N-1}:0] full; wire stall = hold | (|full); assign c[0] = d; assign y = c[{N}];
  genvar g; generate for (g = 0; g < {N}; g = g + 1) begin : l lane{N}_u u(clk, stall, c[g], c[g+1], full[g]); end endgenerate
endmodule
""")
