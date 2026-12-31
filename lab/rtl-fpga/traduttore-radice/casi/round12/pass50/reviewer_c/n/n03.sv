module n03 (input clk, rst, en, done, a, input [7:0] d, output reg [7:0] y, output reg [1:0] run);
  always @(posedge clk) if (rst) run <= 0; else begin if (en) run[a] <= 1; if (done) run[~a] <= 0; end
  reg [7:0] q; always @(posedge clk) q <= d;
  always @(run or q or a) y = run[a] ? q : 8'd0;
endmodule
