module t(input clk, input [7:0] a, input s, output logic [63:0] y);
 logic [15:0] h [4]; logic b [4];
 always_ff @(posedge clk) begin h[a[3:2]] <= {a,a}; b[a[1:0]] <= s; end
 wire [31:0] m = h[a[1:0]] * h[a[3:2]]; logic [63:0] acc; always_ff @(posedge clk) acc <= acc + m; assign y = acc;
endmodule
