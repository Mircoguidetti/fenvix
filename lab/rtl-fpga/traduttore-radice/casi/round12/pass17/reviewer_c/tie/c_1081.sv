module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [30:0] o0, output logic [39:0] o1);
 wire tie = 1'b1;
 wire signed [127:0] k0; src #(128,128'h3303022293a618161119d8a99b4312bd) s0(k0);
 logic signed [31:0] k1; assign k1 = 32'h57;
 wire [0:0] k2; src #(1,1'h0) s2(k2);
 logic signed [127:0] k3; assign k3 = 128'h80000000000000000000000000000000;
 logic signed [64:0] k4; always_comb begin k4 = 65'h0; if (tie) k4 = 65'h1ffffffffffffffff; end
 logic signed [31:0] q0;
 logic [30:0] q1;
 logic [63:0] q2;
 always_ff @(posedge clk) if (($unsigned(k3) <<< 16'h0)) q0 <= $signed(k4);
 always_ff @(posedge clk) if ((8'($unsigned(k4)))) q1 <= (((q1 + q1[30:27]) >> (1'h1 / k0)) | ((q0 / q1) & (1'h1 ^ $unsigned(k0))));
 always_ff @(posedge clk) if ((&y)) q2 <= (u[k1[6:0] +: 4] > z[k0[6:0] +: 1]);
 always_comb begin o0 = ((k0 ? k1 : $unsigned(k1)) << k4); if (u) o0 = {($signed(k2) != k0[127:123]), (k0[127:48] | k3)}; end
 assign o1 = (y % k2);
endmodule
