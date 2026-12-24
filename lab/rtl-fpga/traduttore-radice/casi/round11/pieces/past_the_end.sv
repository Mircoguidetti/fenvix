module past_the_end(input clk, input [3:0] a, input [7:0] d, output reg [7:0] y, output [7:0] z);
  reg [7:0] m [0:4]; reg [7:0] r [0:2]; integer k; localparam FAR = 9;
  always @(posedge clk) begin m[a] <= d; y <= m[a]; r[FAR] <= d; r[a[1:0]] <= d; for (k = 0; k < 5; k = k + 1) if (d[k]) m[k + 3] <= d ^ k; end assign z = r[a] ^ r[FAR];
endmodule
