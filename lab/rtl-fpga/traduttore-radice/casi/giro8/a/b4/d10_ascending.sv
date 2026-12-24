module d10_ascending(input clk, input [0:7] a, input [7:0] b, input s, output reg [0:7] q, output reg [0:7] r); initial q = 8'hA5; always @(posedge clk) begin if (s) q[1:3] <= a[2:4]; if (b[0]) q[6] <= a[0]; r <= {a[0:3], b[7:4]} + q; end
endmodule
