module xd3(input clk, input [1:0] i, j, input we, input [15:0] d, input [7:0] a, output logic [23:0] y, output logic [8:0] z);
 logic [15:0] m[4]; always_ff @(posedge clk) if (we) m[i] <= d;
 wire [31:0] diff = m[i] - m[j]; assign y = {a, diff[31:16]};  wire [31:0] di2 = m[i] - m[0]; assign z = {a, di2[31]};
endmodule
