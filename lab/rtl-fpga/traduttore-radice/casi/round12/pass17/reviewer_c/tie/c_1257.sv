module src #(parameter W=1, parameter [W-1:0] K=0)(output [W-1:0] y); assign y = K; endmodule
module t(input clk, input [31:0] x, input signed [7:0] y, input [99:0] z, input signed [63:0] u, output logic [39:0] o0, output logic signed [32:0] o1);
 wire tie = 1'b0;
 logic signed [15:0] ak0 [2]; assign ak0[0] = 16'hdbf3; assign ak0[1] = 16'h8000; wire signed [15:0] k0 = ak0[tie];
 logic [69:0] k1 = 70'h1;
 logic [69:0] k2; assign k2 = 70'h0;
 logic [31:0] ak3 [2]; assign ak3[0] = 32'h1; assign ak3[1] = 32'h5a; wire [31:0] k3 = ak3[tie];
 wire signed [63:0] k4 = 64'h1;
 logic [0:0] q0;
 always_ff @(posedge clk) if ((k2[u[6:0] +: 8] - 1'h1)) q0 <= ((y ? q0 : 128'h7fffffffffffffffffffffffffffffff) / k1[k0[6:0] +: 4]);
 assign o0 = (((u * z[99:80]) <<< {k3, 64'h7fffffffffffffff}) >> k3[31:20]);
 assign o1 = (((k1 <<< k1) < (q0 & k0)) >> ((x | q0) & (128'hcec3914a5463252171514cb385d8e7bf ? k4 : k2[y[6:0] +: 4])));
endmodule
