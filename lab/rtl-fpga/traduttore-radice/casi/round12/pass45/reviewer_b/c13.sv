module c13(input clk, rst, input [3:0] a, output logic [3:0] c0, c1, c2); // blocking races + temp
 logic [3:0] t, u; always @(posedge clk) begin t = a ^ c0; if (rst) t = 0; c0 <= t; u = t + 1; c1 <= u; end always @(posedge clk) begin : b reg [3:0] t; t = c2; repeat (3) t = {t[2:0], t[3] ^ a[0]}; c2 <= rst ? 4'd1 : t; end endmodule
