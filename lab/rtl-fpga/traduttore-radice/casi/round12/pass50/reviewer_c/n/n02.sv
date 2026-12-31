module n02 (input clk, rst, en, done, input [7:0] d, output reg [7:0] y, output reg run);
  always @(posedge clk) if (rst) run <= 0; else begin if (en) run <= 1; if (done) run <= 0; end
  reg [7:0] q; always @(posedge clk) q <= d;
  always @(run or q) y = run ? q : 8'd0;
endmodule
