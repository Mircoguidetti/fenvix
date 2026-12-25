module rf128(input clk, rst_n, input [7:0] a, b, input we, input [31:0] d, output logic [31:0] x);
 logic [31:0] m[128];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<128;i++) m[i] <= 0; else if (we) m[a%128] <= d;
 assign x = m[b%128];
endmodule
