module b06(input clk, rst_n, input signed [7:0] x, input signed [3:0] sh, input [3:0] u, output logic signed [15:0] y0, y1, output logic [15:0] y2, y3, output logic signed [4:0] y4, output logic [7:0] y5, y6);
 // sign mix
 always_ff @(posedge clk) begin y0 <= x * u; y1 <= x * $signed({1'b0, u}); y2 <= x >>> u[2:0]; y3 <= {8'd0, x} >>> u; y4 <= (x + sh) >>> 4; y5 <= (x < 0) ? -x : x; y6 <= x / 8'sd4 + x % 8'sd3 - (sh ** 2); end
endmodule
