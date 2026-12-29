module t(input logic clk, input logic [130:0] a, b, input logic [7:0] n, output logic [130:0] s, d, output logic lt, slt, output logic [261:0] m, output logic [130:0] sh, output logic [64:0] q, output logic [7:0] c, output logic [130:0] dv);
 always_ff @(posedge clk) begin s <= a + b; d <= a - b; lt <= a < b; slt <= $signed(a) < $signed(b); m <= a * b; sh <= $signed(a) >>> n; q <= a[n[5:0] +: 65]; c <= $countones(a ^ b); dv <= a / (b | 1); end
endmodule
