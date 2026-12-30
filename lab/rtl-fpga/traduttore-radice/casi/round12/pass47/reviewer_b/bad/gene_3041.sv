
module g3041(input logic clk, rn, k0, en, input logic [7:0] a, b, input logic [32:0] c, input logic [69:0] d, input logic [2:0] s, output logic [3:0] ov1, output logic [39:0] ov2, output logic [64:0] ov3, output logic [47:0] ov4);
  logic [3:0] v1; always_comb begin v1 = 4'(s); unique0 case (a[4:1]) 3: v1 = 4'(b); 4: v1[1:0] = 2'(b >> 6); endcase end
  logic [39:0] v2; always @* if ((v1 == 1)) v2 = (40'($signed(s)) | (40'($signed(b)) ^ 40'(d)));
  logic [64:0] v3; always_comb begin v3 = 65'($signed(65'({<<2{65'($signed(c))}})) >>> s); for (int i = 1; i < 65; i += 3) begin if (b[i % 8]) continue; v3[i] = v3[64 - i] ^ 1'(v1); end end
  logic [7:0] v4a [6]; logic [47:0] v4; always_ff @(posedge clk) begin if (v3[38]) v4a[1:5] <= v4a[0:4]; v4a[0] <= (8'(s) * 8'(s)); if ((c == 3)) v4a[3'($signed(s))] <= 8'(v1); end assign v4 = {v4a[0], v4a[1], v4a[2], v4a[3], v4a[4], v4a[5]};
  assign ov1 = v1;
  assign ov2 = v2;
  assign ov3 = v3;
  assign ov4 = v4;
endmodule
