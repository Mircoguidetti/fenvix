module t(input clk, input [7:0] a, input s, output logic [63:0] y);
 logic [15:0] h [4]; logic b [4];
 always_ff @(posedge clk) begin h[a[3:2]] <= {a,a}; b[a[1:0]] <= s; end
 assign y = {32'(32'(h[a[1:0]]) * 32'(h[a[3:2]])), 32'd7};
endmodule
