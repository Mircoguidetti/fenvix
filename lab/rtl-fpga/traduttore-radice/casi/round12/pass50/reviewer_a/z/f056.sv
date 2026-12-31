module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) begin static logic [7:0] k = 3; k = k ^ a; y <= k; end
endmodule
