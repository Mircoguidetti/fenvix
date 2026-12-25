module t(input clk, input [7:0] d, input [127:0] en, output logic [7:0] o);
 logic [7:0] m [512]; for (genvar g=0; g<128; g++) begin : lane
  always_ff @(posedge clk) if (en[g]) for (int j=0; j<4; j++) m[g*4+j] <= d + m[(g*4+j+1)%512];
 end
 assign o = m[0]^m[511];
endmodule
