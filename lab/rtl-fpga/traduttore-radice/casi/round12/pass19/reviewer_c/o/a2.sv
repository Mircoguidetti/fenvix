module t(input clk, input [3:0] req, output reg [3:0] gnt);
reg [1:0] last; always_ff @(posedge clk) begin gnt <= 0; for (int i = 1; i <= 4; i++) begin automatic int k = (last + i) % 4; if (req[k]) begin gnt <= 1 << k; last <= k; break; end end end
endmodule
