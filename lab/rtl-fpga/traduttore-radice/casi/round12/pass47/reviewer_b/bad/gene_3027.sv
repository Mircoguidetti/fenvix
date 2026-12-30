
module g3027(input logic clk, rn, k0, en, input logic [7:0] a, b, input logic [32:0] c, input logic [69:0] d, input logic [2:0] s, output logic [47:0] ov1, output logic [10:0] ov2, output logic [11:0] ov3, output logic [39:0] ov4, output logic [3:0] ov5);
  logic [7:0] v1a [6]; logic [47:0] v1; always_ff @(posedge clk) begin if (!k0) v1a[1:5] <= v1a[0:4]; v1a[0] <= (8'(s) << s); if (!en) v1a[3'(s)] <= 8'(d); end assign v1 = {v1a[0], v1a[1], v1a[2], v1a[3], v1a[4], v1a[5]};
  logic [10:0] v2; always_comb casez (c[5:2]) 4'b1???: v2 = 11'(b); 4'b01?0: v2 = 11'(b); 4'b001?: v2 = '1; default: v2 = c[24:14]; endcase
  logic [11:0] v3; always_comb begin v3 = (12'({<<1{d[40:29]}}) * 12'($signed(v2))); for (int i = 1; i < 4; i += 1) begin if (b[i % 8]) break; v3[i] = v3[11 - i] ^ d[30:30]; end end
  logic [39:0] v4; always_latch if (en) v4 = 40'($signed(40'({<<2{40'(s)}})) >>> s);
  logic [3:0] v5, v6; always_ff @(posedge clk) begin v6 = (4'(c >> a[2:0]) ^ 4'($signed(a[5:2]) >>> 1)); if (v3[7]) v6 = v6 + 4'(1); v5 <= v6; v6 = v6 ^ (a[3:0] * 4'(c >> 29)); if ((d == 3)) v5[3] <= ^v6; end
  assign ov1 = v1;
  assign ov2 = v2;
  assign ov3 = v3;
  assign ov4 = v4;
  assign ov5 = v5;
endmodule
