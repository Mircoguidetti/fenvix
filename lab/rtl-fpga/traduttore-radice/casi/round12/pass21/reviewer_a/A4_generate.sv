module region #(parameter logic [15:0] LAST = 0)(input [15:0] a, output hit); assign hit = a <= LAST; endmodule
module t(input clk, input [4:0] n, output lo, hi, elo, ehi); wire [15:0] a = 16'h0100 + n;
  if (1) begin : small_ localparam logic [7:0]  BASE = 8'hf0;     region #(.LAST(BASE + 8'h20))  u(a, lo); end
  if (1) begin : large_ localparam logic [15:0] BASE = 16'h1000;  region #(.LAST(BASE + 16'h20)) u(a, hi); end
  assign elo = a <= 16'h0110; assign ehi = a <= 16'h1020;
endmodule
