module t(input logic clk, input logic [31:0] a, n, output logic [31:0] y, z);
 always_ff @(posedge clk) begin y <= a << n; z <= $signed(a) >>> n; end
endmodule
