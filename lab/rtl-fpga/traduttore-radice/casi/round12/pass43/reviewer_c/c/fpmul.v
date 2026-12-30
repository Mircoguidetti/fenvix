/* fused multiply-accumulate, fp32 style, three stages, leading zero tree, 2 authors */
module lzc #(parameter W = 64) (input [W-1:0] i, output [$clog2(W)-1:0] c, output z);
  generate
    if (W == 2) begin assign c = ~i[1]; assign z = ~|i; end
    else begin
      wire [$clog2(W)-2:0] ch, cl; wire zh, zl;
      lzc #(W/2) h (i[W-1:W/2], ch, zh); lzc #(W/2) l (i[W/2-1:0], cl, zl);
      assign c = zh ? {1'b1, cl} : {1'b0, ch}; assign z = zh & zl;
    end
  endgenerate
endmodule
module fma (input clk, input rstn, input vi, input [31:0] a, b, c, input neg, output reg vo, output reg [31:0] r, output reg nx);
  reg v1, v2;
  reg [47:0] p1; reg signed [9:0] ep1, ec1; reg sp1, sc1; reg [23:0] mc1; reg spc1; reg [31:0] spv1;
  wire az = ~|a[30:23], bz = ~|b[30:23], cz = ~|c[30:23];
  wire anan = &a[30:23] & |a[22:0], bnan = &b[30:23] & |b[22:0], cnan = &c[30:23] & |c[22:0];
  wire ainf = &a[30:23] & ~|a[22:0], binf = &b[30:23] & ~|b[22:0], cinf = &c[30:23] & ~|c[22:0];
  wire inv = (ainf & bz) | (binf & az) | ((ainf | binf) & cinf & (a[31] ^ b[31] ^ neg ^ c[31]));
  always @(posedge clk) if (vi) begin
    p1 <= {~az, a[22:0]} * {~bz, b[22:0]}; ep1 <= a[30:23] + b[30:23] - 127; ec1 <= {2'b0, c[30:23]};
    sp1 <= a[31] ^ b[31] ^ neg; sc1 <= c[31]; mc1 <= cz ? 24'd0 : {1'b1, c[22:0]};
    spc1 <= anan | bnan | cnan | ainf | binf | cinf;
    spv1 <= (anan | bnan | cnan | inv) ? 32'h7fc00000 : (ainf | binf) ? {a[31] ^ b[31] ^ neg, 8'hff, 23'h0} : c;
  end
  wire signed [10:0] d = ep1 - ec1;
  wire [75:0] pe = {2'b0, p1, 26'b0}, ce0 = {3'b0, mc1, 49'b0};
  wire big = d > 75 || d < -75; wire [6:0] sh = d < 0 ? -d : d;
  wire [75:0] x = d >= 0 ? pe : ce0, y0 = d >= 0 ? ce0 : pe;
  wire [75:0] ysh = big ? 76'd0 : y0 >> sh; wire stk = big ? |y0 : |(y0 & ((76'd1 << sh) - 76'd1));
  reg [76:0] s2; reg signed [9:0] e2; reg sg2; reg spc2; reg [31:0] spv2;
  wire sx = d >= 0 ? sp1 : sc1, sy = d >= 0 ? sc1 : sp1;
  wire [76:0] add = {x, 1'b0} + {ysh, stk}, dif = {x, 1'b0} - {ysh, stk};
  always @(posedge clk) if (v1) begin
    s2 <= (sx == sy) ? add : dif[76] ? -dif : dif; sg2 <= (sx == sy) ? sx : sx ^ dif[76]; e2 <= d >= 0 ? ep1 : ec1; spc2 <= spc1; spv2 <= spv1;
  end
  wire [6:0] lz; wire zz; lzc #(128) u (.i({s2, 51'b0}), .c(lz), .z(zz));
  wire [76:0] nm = s2 << lz; wire signed [10:0] en = e2 - $signed({4'b0, lz}) + 11'sd3;
  wire g = nm[52], st = |nm[51:0]; wire [24:0] mr = {1'b0, nm[76:53]} + (g & (st | nm[53]));
  wire signed [10:0] ef = en + mr[24];
  always @(posedge clk) begin
    nx <= (g | st) & ~spc2;
    casex ({spc2, zz | (ef <= 0), ef >= 255})
      3'b1xx: r <= spv2; 3'b01x: r <= {sg2 & ~zz, 31'b0}; 3'b001: r <= {sg2, 8'hff, 23'b0};
      default: r <= {sg2, ef[7:0], mr[24] ? mr[23:1] : mr[22:0]};
    endcase
  end
  always @(posedge clk or negedge rstn) if (!rstn) {vo, v2, v1} <= 3'b0; else {vo, v2, v1} <= {v2, v1, vi};
endmodule
