module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [0:0] o0, output logic [15:0] o1);
 wire tie = 1'b0;
 wire [31:0] k0; src #(32,32'h80000000) s0(k0);
 logic [30:0] k1; always_comb begin k1 = 31'h4a9fbf0a; if (tie) k1 = 31'h3fffffff; end
 wire [30:0] k2 = 31'h1;
 wire signed [127:0] k3; src #(128,128'h0) s3(k3);
 wire [2:0] k4; src #(3,3'h1) s4(k4);
 logic [2:0] q0;
 logic signed [31:0] q1;
 logic [99:0] q2;
 always_ff @(posedge clk) q0 <= (((!k1) + (k4 == $unsigned(k3))) / ((33'h1c != 1'h1) * (~100'h0)));
 always_ff @(posedge clk) if ((~k1)) q1 <= (5'(q2));
 always_ff @(posedge clk) q2 <= ((31'h40000000 <<< ($unsigned(k1) & q0)) ~^ ((u * x[31:27]) ? (q0 ~^ x) : (k0[31:25] ? k3[k3[6:0] +: 1] : y[7:3])));
 assign o0 = k1;
 always_comb begin o1 = $signed(q1); if (q1[k4 +: 8]) o1 = ((x >> q0) >>> {k1, k3}); end
endmodule
