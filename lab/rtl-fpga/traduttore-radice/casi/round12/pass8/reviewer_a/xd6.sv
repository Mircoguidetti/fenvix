module xd6(input clk, input [1:0] i, j, input we, input [7:0] d, input [7:0] a, output logic [31:0] y);
 logic [7:0] m[4]; always_ff @(posedge clk) if (we) m[i] <= d;
 wire [31:0] diff = m[i] - m[j]; assign y = {a, diff[31:8]};
endmodule
