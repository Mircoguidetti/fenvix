module region #(parameter logic [15:0] LAST = 0)(input [15:0] a, output hit); assign hit = a <= LAST; endmodule
module t(input clk, input [4:0] n, output lo, elo); wire [15:0] a = 16'h0100 + n;
  if (1) begin : small_ localparam logic [7:0]  BASE = 8'hf0;     region #(.LAST(BASE + 8'h20))  u(a, lo); end
  assign elo = a <= 16'h0110;
endmodule
