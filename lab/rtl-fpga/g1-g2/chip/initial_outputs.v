// round 33 (MEDIUM, five reviewers): outputs with a first value set by an `initial` block change at time 0, and a bench
// block that waits for them sees it; one with the value in its declaration (through an assign) does not. q and Q: names
// that differ only in the case, for the -Wall check
module iou(input clk, input rst_n, output reg ready, output reg [7:0] q, output [3:0] Q, output reg late);
  reg [3:0] n = 4'd9;
  assign Q = n;
  initial begin ready = 1'b1; q = 8'd5; end
  initial late = 1'b1;
  always @(posedge clk) begin
    n <= n + 4'd1;
    late <= n[0];
    if (!rst_n) begin ready <= 1'b1; q <= 8'd5; end
    else begin ready <= ~q[1]; q <= q + 8'd1; end
  end
endmodule
