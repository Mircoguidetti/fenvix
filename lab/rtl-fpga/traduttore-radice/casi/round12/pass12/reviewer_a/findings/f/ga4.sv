module ga4(input clk, input [3:0] a, output logic [3:0] y, output logic [7:0] n);
 logic [3:0] w; always @(a) w = a + 1; always @(w or a[0]) y = w ^ {4{a[0]}}; always @(posedge clk) begin : b1 reg [7:0] t; t = n; repeat (3) t = t + a; n <= t; if (a == 3) disable b1; n[0] <= 1; end
endmodule
