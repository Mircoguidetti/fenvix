module rf256(input clk, rst_n, input [7:0] a, b, input we, input [31:0] d, output logic [31:0] x);
 logic [31:0] m[256];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<256;i++) m[i] <= 0; else if (we) m[a%256] <= d;
 assign x = m[b%256];
endmodule
