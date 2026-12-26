module t(input clk, input [3:0] d, output reg [7:0] hit);
  logic [7:0] pat; always_comb pat = 8'hA5;
  always_ff @(posedge clk) begin hit <= 0; for (int i = 0; i < 8; i++) if (d == pat[i +: 4]) hit[i] <= 1'b1; end
endmodule
