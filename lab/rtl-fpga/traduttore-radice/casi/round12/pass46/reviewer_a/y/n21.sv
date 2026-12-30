module n21(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 always_ff @(posedge clk) begin : bl if (en) disable bl; q <= q + 1; end always_ff @(posedge clk) begin o <= 0; for (int k = 0; k < 8; k++) begin if (a[k]) begin o <= k; break; end end end
endmodule
