module t(input clk, input [7:0] a, input s, output logic [63:0] y);
 logic [3:0] b; always_ff @(posedge clk) b[a[1:0]] <= s;
 assign y = b[a[1:0]] ? 64'h1_0000_0004 : 64'd5;
endmodule
