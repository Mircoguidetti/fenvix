// wide vectors (>4096) in comb logic, partially written, read of others' bits twice
module w1(input clk, input [63:0][63:0] a, input [5:0] s, output logic [63:0] y, z);
 logic [63:0][63:0] v;
 for (genvar i=32;i<64;i++) assign v[i] = a[i] ^ 64'(i);
 always_comb begin for (int i=0;i<32;i++) v[i] = a[i]; y = v[0]; z = v[3]; end
endmodule
module w2(input clk, input [63:0][63:0] a, input [5:0] s, output logic [63:0] y, z);
 logic [63:0][63:0] v;
 for (genvar i=32;i<64;i++) assign v[i] = a[i] ^ 64'(i);
 always_comb begin for (int i=0;i<32;i++) v[i] = a[i]; y = v[0]; z = v[40]; end
endmodule
module w3(input clk, input [63:0][63:0] a, input [5:0] s, output logic [63:0] y, z);
 logic [63:0][63:0] v;
 for (genvar i=32;i<64;i++) assign v[i] = a[i] ^ 64'(i);
 always_comb begin for (int i=0;i<32;i++) v[i] = a[i]; y = v[33]; z = v[40]; end
endmodule
// latch by half
module w4(input clk, en, input [63:0][63:0] a, input [5:0] s, output logic [63:0] y, z);
 logic [63:0][63:0] v;
 always_latch begin for (int i=0;i<64;i++) if (en) v[i] = a[i]; y = v[0]; z = v[3] + v[s]; end
endmodule
// registers written with = and re-read, order in bits
module w5(input clk, en, input [63:0][63:0] a, input [5:0] s, output logic [63:0] y, z);
 logic [63:0][63:0] v;
 always_ff @(posedge clk) begin for (int i=0;i<64;i++) begin if (en) v[i] = a[i]; y <= v[i] + y; if (i==5) v[i-1][7:0] = v[i][15:8]; if (a[i][3]) v[i][63:32] = v[i][31:0]; end z <= v[s]; end
endmodule
