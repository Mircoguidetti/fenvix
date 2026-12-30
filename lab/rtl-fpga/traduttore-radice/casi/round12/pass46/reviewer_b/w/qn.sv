module qn #(L=128) (input clk, input [L-1:0][31:0] a, input [31:0] m, input [5:0] s, input signed [7:0] z, output logic [L-1:0][7:0] q, output logic signed [7:0] mx, output logic [6:0] ix); // requantisation with rounding and saturation, then a maximum
 logic signed [63:0] p [L]; always_ff @(posedge clk) for (int i=0;i<L;i++) begin p[i] <= $signed(a[i]) * $signed({1'b0, m}); begin automatic logic signed [63:0] r = (p[i] + (64'sd1 <<< s >>> 1)) >>> s; r += z; q[i] <= r > 127 ? 8'sd127 : r < -128 ? -8'sd128 : r[7:0]; end end
 always_ff @(posedge clk) begin automatic logic signed [7:0] b = $signed(q[0]); automatic int k = 0; for (int i=1;i<L;i++) if ($signed(q[i]) > b) begin b = q[i]; k = i; end mx <= b; ix <= k; end
endmodule
