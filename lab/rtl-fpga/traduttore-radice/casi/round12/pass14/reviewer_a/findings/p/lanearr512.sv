module t(input clk, input [7:0] d, input [511:0] en, output logic [7:0] o);
 logic [7:0] m [2048]; for (genvar g=0; g<512; g++) begin : lane
  always_ff @(posedge clk) if (en[g]) for (int j=0; j<4; j++) m[g*4+j] <= d + m[(g*4+j+1)%2048];
 end
 assign o = m[0]^m[2047];
endmodule
