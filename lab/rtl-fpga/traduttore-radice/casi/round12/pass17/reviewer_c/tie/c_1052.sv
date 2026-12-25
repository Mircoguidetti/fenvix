module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [32:0] o0);
 wire tie = 1'b0;
 logic [69:0] k0; always_comb begin k0 = 70'h3fffffffffffffffff; if (tie) k0 = 70'h3fffffffffffffffff; end
 logic signed [64:0] k1; always_comb begin k1 = 65'h1ffffffffffffffff; if (tie) k1 = 65'h21; end
 logic signed [30:0] k2; assign k2 = 31'h40000000;
 logic [7:0] q0;
 logic signed [30:0] q1;
 logic signed [39:0] q2;
 always_ff @(posedge clk) q0 <= (($signed(k0) & k1) * u[63:0]);
 always_ff @(posedge clk) q1 <= ($signed(q2) <= $signed(z));
 always_ff @(posedge clk) if ((k2 & z[q0[6:0] +: 8])) q2 <= (-x);
 assign o0 = ((k0 ^ q2) ? (q2[k1[6:0] +: 8] >>> k1[64:24]) : ($unsigned(u) == q2));
endmodule
