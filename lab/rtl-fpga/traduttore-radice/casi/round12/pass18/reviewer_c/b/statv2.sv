module t(input clk, input [7:0] a, output logic [7:0] y, z);
 always_ff @(posedge clk) begin static logic [7:0] k = 5; k = k + a; z <= k; end assign y = z; endmodule
