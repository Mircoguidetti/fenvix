module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [63:0] o0, output logic [69:0] o1, output logic [127:0] o2);
 wire tie = 1'b0;
 logic [0:0] ak0 [2]; assign ak0[0] = 1'h1; assign ak0[1] = 1'h1; wire [0:0] k0 = ak0[tie];
 logic [63:0] k1; assign k1 = 64'h8000000000000000;
 logic signed [15:0] q0;
 logic signed [63:0] q1;
 always_ff @(posedge clk) if ((11'(x))) q0 <= k1;
 always_ff @(posedge clk) q1 <= (($unsigned(k0) ? x : q0[15:12]) % (y == z));
 assign o0 = q1;
 always_comb begin o1 = ((4'(k0)) <<< (64'h7fffffffffffffff >> k0)); if (k1[z[6:0] +: 4]) o1 = ((z >= 8'h1) >>> (^q1)); end
 assign o2 = ((1'h0 | y) == (k0 * 32'h7fffffff));
endmodule
