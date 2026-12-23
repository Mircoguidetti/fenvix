module t(input clk, input rst_n, input a, input [3:0] x, output reg [3:0] q, output y);
  parameter DROP = 0;
  reg drop;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 4'd0; drop <= 1'b0; end else begin if (DROP) drop <= a; if (a && !drop) q <= x; end
  assign y = q[0] & ~drop;
endmodule
