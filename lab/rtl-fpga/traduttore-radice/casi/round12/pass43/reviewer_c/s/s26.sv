module s26(input clk, input [4:0] a, output logic [15:0] q); // sine table with real math
 logic [15:0] r[32]; initial for (int i=0;i<32;i++) r[i] = $rtoi($sin(3.14159*i/32.0)*32767.0); always_ff @(posedge clk) q <= r[a]; endmodule
