
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] w1, r1; wire full = w1 - r1 == 7; always_ff @(posedge clk) begin if (a[0] && !full) w1 <= w1 + 1'b1; if (a[1] && w1 != r1) r1 <= r1 + 1'b1; end assign o = full; logic [2:0] w2, r2; always_ff @(posedge clk) begin if (a[0] && !e[0]) w2 <= w2 + 1; if (a[1] && w2 != r2) r2 <= r2 + 1; end assign e = {29'b0, w2} - {29'b0, r2} == 7;
endmodule
