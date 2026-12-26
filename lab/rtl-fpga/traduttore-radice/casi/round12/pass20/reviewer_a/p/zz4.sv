
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] w1, r1; logic [7:0] m [8]; wire [2:0] cnt = w1 - r1; wire full = w1 - r1 == 3'd7; always_ff @(posedge clk) begin if (a[0] && !full) begin m[w1] <= b; w1 <= w1 + 1'b1; end if (a[1] && w1 != r1) r1 <= r1 + 1'b1; end assign o = {full, cnt}; logic [31:0] k = 0; always_ff @(posedge clk) k <= k + (a[0] && k != 7) - (a[1] && k != 0); assign e = {k == 7, k[2:0]};
endmodule
