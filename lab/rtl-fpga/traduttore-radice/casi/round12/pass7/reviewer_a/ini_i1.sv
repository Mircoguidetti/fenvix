module t(input clk, input [7:0] a, output logic [7:0] y, z, w);
 logic [7:0] m [4]; logic [7:0] s [2]; logic [7:0] k [2];
 initial begin for (int i=0;i<4;i++) m[i] = 8'(i*17); s[0] = m[2]; s[1] = 8'h44; end
 always_ff @(posedge clk) begin s[1] <= s[0]; s[0] <= m[a[1:0]]; end
 assign k[0] = m[3]; assign k[1] = s[1] ^ k[0]; assign y = k[1]; assign z = s[1]; assign w = m[1];
endmodule
