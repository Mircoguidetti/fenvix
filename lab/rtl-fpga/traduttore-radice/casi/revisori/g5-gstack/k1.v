module t(input clk, input rst, input a, input [3:0] x, output reg [3:0] q, output y);
  parameter DROP = 0;
  reg drop, drop_n;
  always @* begin drop_n = drop; if (DROP) drop_n = a; end
  always @(posedge clk) if (rst) begin q <= 4'd0; drop <= 1'b0; end else begin drop <= drop_n; if (a && !drop) q <= x; end
  assign y = q[0] & ~drop;
endmodule
