module rs(input clk, input rst_n, output reg o); reg r; always @(posedge clk or negedge rst_n) if (!rst_n) {o,r} <= 0; else {o,r} <= {r,1'b1}; endmodule
module t(input clk, input rst_n, input a, input [3:0] x, output reg [3:0] q);
  wire r2; rs u(.clk(clk), .rst_n(rst_n), .o(r2));
  always @(posedge clk or negedge r2) if (!r2) q <= 4'd5; else if (a) q <= x;
endmodule
