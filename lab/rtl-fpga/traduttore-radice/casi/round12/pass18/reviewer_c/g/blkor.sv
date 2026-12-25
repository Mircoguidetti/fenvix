module t(input clk, input [3:0] a, output reg [3:0] x, y, z); reg [3:0] p, q; always @(posedge clk) begin p = a + 1; q <= p; x <= q; p = p ^ q; y <= p; z <= {p[1:0], q[1:0]}; end endmodule
