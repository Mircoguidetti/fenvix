module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [39:0] o0, output logic [30:0] o1, output logic [0:0] o2);
 wire tie = 1'b1;
 logic [39:0] ak0 [2]; assign ak0[0] = 40'h0; assign ak0[1] = 40'hffffffffff; wire [39:0] k0 = ak0[tie];
 logic signed [7:0] k1; always_comb begin k1 = 8'h65; if (tie) k1 = 8'h7f; end
 logic signed [2:0] k2 = 3'h4;
 logic [99:0] k3; always_comb begin k3 = 100'ha76be4ae6605f83ae16ed7733; if (tie) k3 = 100'h7ffffffffffffffffffffffff; end
 logic signed [39:0] k4; always_comb begin k4 = 40'h0; if (tie) k4 = 40'h8000000000; end
 logic signed [30:0] q0;
 logic [39:0] q1;
 logic [127:0] q2;
 always_ff @(posedge clk) if ((k1 >> q0[30:8])) q0 <= (x - $unsigned(k3));
 always_ff @(posedge clk) q1 <= ((|k0) * ($unsigned(k4) ? q2 : k3));
 always_ff @(posedge clk) if (k0) q2 <= (4'($unsigned(y)));
 always_comb begin o0 = ((q2[127:24] < u) ^ (70'h8b ~^ x[31:7])); if ((k3 / k2)) o0 = ((k0 / 32'h27) > (k4[39:9] ? u : k4[39:25])); end
 assign o1 = ((64'h35f95d84e619b3dd ^ x) & {64'h5aad5ee53d1d8413, k0[k0[6:0] +: 1]});
 always_comb begin o2 = 64'h1; if ((y < q0)) o2 = (($signed(y) >> k3[99:55]) & (~k4)); end
endmodule
