module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [31:0] o0, output logic signed [30:0] o1, output logic signed [127:0] o2);
 wire tie = 1'b1;
 logic signed [15:0] k0 = 16'h8000;
 wire signed [39:0] k1 = 40'hffffffffff;
 logic [31:0] ak2 [2]; assign ak2[0] = 32'h80000000; assign ak2[1] = 32'h7fffffff; wire [31:0] k2 = ak2[tie];
 logic [64:0] k3; always_comb begin k3 = 65'h10000000000000000; if (tie) k3 = 65'h1ffffffffffffffff; end
 wire signed [64:0] k4; src #(65,65'h0) s4(k4);
 logic signed [0:0] q0;
 always_ff @(posedge clk) if ((z % z)) q0 <= (&(32'(x[31:30])));
 always_comb begin o0 = (!{y, k3}); if ((u ~^ q0)) o0 = (u[x[6:0] +: 8] >> (z <= u)); end
 always_comb begin o1 = ((7'(y)) - (100'h57 <= $unsigned(y))); if (q0) o1 = ((u % k3) + (~k3[64:54])); end
 always_comb begin o2 = ((k2 != k2) / (z[99:34] - 8'h7f)); if ((17'(x[k3[6:0] +: 4]))) o2 = {(z >> k3), (k4 >> $signed(k0))}; end
endmodule
