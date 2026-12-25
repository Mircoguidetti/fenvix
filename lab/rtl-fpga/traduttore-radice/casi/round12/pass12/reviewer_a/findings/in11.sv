module in11(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
 logic en; initial begin en = 1; en <= 0; end
 always_latch if (en) q = 8'd5;
 always_ff @(posedge clk) y <= q + d;
endmodule
