
module g3046(input logic clk, ck2, rn, k0, en, input logic [7:0] a, b, input logic [32:0] c, input logic [69:0] d, input logic [2:0] s, output logic [7:0] ov2, output logic [7:0] ov3, output logic [15:0] ov5, output logic [0:0] ov6);
  logic [7:0] v1 [4]; logic [7:0] v2; always_ff @(posedge ck2) if (s[1]) begin v1[v1[c[7:6]][1:0]][a[4:3] +: 2] = a[5:4]; v1[v1[c[7:6]][1:0]][a[4:3] +: 2] = a[5:4]; end always_comb begin v2 = '0; for (int i = 0; i < 4; i++) if (i == b[3:2]) v2 |= v1[i]; end
  logic [7:0] v3, v4; always_ff @(posedge clk) begin v4 = ((8'($signed(b)) * c[25:18]) >> 2); if (v2[6]) v4 = v4 + 8'(1); v3 <= v4; v4 = v4 ^ ((^c) ? 8'(s) : 8'(c >> 3)); if (k0) v3[4] <= ^v4; end
  logic v5l; always_latch if (!clk) v5l = k0; wire v5g = clk & v5l; logic [15:0] v5; always_ff @(posedge v5g) v5 <= (16'(b) * 16'($signed(b)));
  logic [0:0] v6 = 1'(5); always @(negedge clk or posedge k0) if (k0) v6 <= '1; else v6 <= ((c == 0) ? (b[2] ? v3[0:0] : d[29:29]) : (!k0 ? v3[4:4] : 1'(d)));
  assign ov2 = v2;
  assign ov3 = v3;
  assign ov5 = v5;
  assign ov6 = v6;
endmodule
