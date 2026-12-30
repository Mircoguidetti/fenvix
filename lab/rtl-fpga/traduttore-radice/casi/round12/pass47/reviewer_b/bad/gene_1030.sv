module g1030_m2 #(parameter P = 1) (input logic ck, input logic signed [6:0] i, input logic e, output logic signed [8:0] o); logic signed [6:0] q; always_ff @(posedge ck) if (e) q <= i + P; assign o = q >>> 1; endmodule
module g1030(input logic clk, ck2, rn, k0, en, input logic [7:0] a, b, input logic [32:0] c, input logic [69:0] d, input logic [2:0] s, output logic [64:0] ov1, output logic [10:0] ov2, output logic [8:0] ov3, output logic [7:0] ov4);
  logic [64:0] v1; always_comb begin v1 = (~65'({<<2{65'(d)}})); for (int i = 0; i < 4; i += 3) begin if (a[i % 8]) continue; v1[i] = v1[64 - i] ^ 1'(c >> a[2:0]); end end
  logic [10:0] v2; always_comb begin v2 = v1[13:3]; unique0 case (c[27:24]) 3: v2 = (11'(v1) * v1[61:51]); 4: v2[1:0] = c[29:28]; endcase end
  logic [8:0] v3; g1030_m2 #(.P(-1)) uv3(.ck(clk & en), .i(5'(v1)), .e((^b)), .o(v3));
  logic [7:0] v4; always @(posedge ck2 or posedge k0) if (k0) v4 <= '1; else v4 <= (~((v2 == 1) ? c[28:21] : d[31:24]));
  assign ov1 = v1;
  assign ov2 = v2;
  assign ov3 = v3;
  assign ov4 = v4;
endmodule
