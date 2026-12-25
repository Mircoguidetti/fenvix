module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [127:0] o0, output logic [31:0] o1);
 wire tie = 1'b0;
 logic signed [30:0] k0; always_comb begin k0 = 31'h7f8bf628; if (tie) k0 = 31'h40000000; end
 logic signed [0:0] ak1 [2]; assign ak1[0] = 1'h0; assign ak1[1] = 1'h1; wire signed [0:0] k1 = ak1[tie];
 logic signed [127:0] k2; assign k2 = 128'h1b8524b16098a4f50f15d31ba5be2c17;
 wire [30:0] k3; src #(31,31'h44) s3(k3);
 wire [32:0] k4; src #(33,33'h83) s4(k4);
 logic [30:0] q0;
 logic signed [15:0] q1;
 always_ff @(posedge clk) q0 <= ((^(k4 % u[63:44])) ^ ({q1, 100'h4782ca28b153e56d23610f57f} >>> (q1 & q0)));
 always_ff @(posedge clk) q1 <= (($unsigned(z) == q0) ? (x[k0[6:0] +: 4] ^ $signed(z)) : {x[k2[6:0] +: 8], $unsigned(k4)});
 assign o0 = q0;
 always_comb begin o1 = (31'((q1 < q1))); if ((~$unsigned(y))) o1 = ((3'h3 % z) << {$signed(k2), k1}); end
endmodule
