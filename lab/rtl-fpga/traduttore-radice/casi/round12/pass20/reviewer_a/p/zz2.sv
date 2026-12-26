
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] p; logic [7:0] m [8]; always_ff @(posedge clk) begin p <= p + 1; m[p] <= a; m[p + 3'd1] <= b; end assign o = m[a[2:0]]; logic [2:0] p2; logic [63:0] n; always_ff @(posedge clk) begin p2 <= p2 + 1; n[p2*8 +: 8] <= a; n[{p2 + 3'd1, 3'b0} +: 8] <= b; end assign e = n[a[2:0]*8 +: 8];
endmodule
