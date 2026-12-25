module rf65(input clk, rst_n, input [7:0] a, b, input we, input [31:0] d, output logic [31:0] x);
 logic [31:0] m[65];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<65;i++) m[i] <= 0; else if (we) m[a%65] <= d;
 assign x = m[b%65];
endmodule
