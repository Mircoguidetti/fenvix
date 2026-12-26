module x5(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
typedef enum logic [1:0] {I, J, K} st; st c, n; always_ff @(posedge clk) c <= n;
always_comb begin n = c; unique case (c) I: if (a[0]) n = J; J: n = a[1] ? K : I; K: n = st'(a[1:0]); endcase end
assign q = c.next(); assign r = n; assign s = c == K ? {<<{a}} : b;
endmodule
