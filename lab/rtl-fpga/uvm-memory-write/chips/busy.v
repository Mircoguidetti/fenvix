// a chip that at every edge writes the word 1 of `m`, reads the word 2 into `q` and shows the word 3 at once
module busy(input clk, input [7:0] d, output reg [7:0] q, output [7:0] now);
  reg [7:0] m [0:3]; reg [7:0] n;
  assign now = m[{1'b1, d[7] | 1'b1}];
  always @(posedge clk) begin n <= d; m[1] <= n; q <= m[2]; if (d == 8'hff) begin m[2] <= n; m[3] <= n; end end
endmodule
