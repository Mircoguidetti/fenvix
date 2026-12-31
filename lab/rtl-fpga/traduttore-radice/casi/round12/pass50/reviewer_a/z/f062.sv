module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [16], k [16]; always_ff @(posedge clk) begin m[a[3:0]] <= a; k <= m; end assign y = k[a[3:0]];
endmodule
