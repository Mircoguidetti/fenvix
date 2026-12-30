module c05 #(parameter L=6)(input clk, input signed [9:0] x, output logic signed [19:0] y); // transposed FIR with chain [L:0]
 logic signed [19:0] s [L:0]; localparam logic signed [7:0] H [L] = '{-3, 7, 100, 100, 7, -3}; assign s[L] = '0; for (genvar i=0;i<L;i++) always_ff @(posedge clk) s[i] <= s[i+1] + x * H[i]; assign y = s[0]; endmodule
