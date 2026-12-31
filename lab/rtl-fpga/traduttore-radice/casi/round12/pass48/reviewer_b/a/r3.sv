// fp16 multiplier-adder pipeline hand written with structs in a package
package fp; typedef struct packed {logic s; logic [4:0] e; logic [9:0] m;} f16_t; typedef struct packed {logic s; logic signed [6:0] e; logic [21:0] p; logic z;} prod_t;
  function automatic logic [4:0] lzc22(input logic [21:0] v); lzc22 = 5'd22; for (int i=0;i<22;i++) if (v[i]) lzc22 = 5'(21-i); endfunction
endpackage
module t import fp::*; (input logic clk, input logic en, input f16_t a, b, input f16_t c, output f16_t y, output logic ov);
  prod_t p; f16_t c1; logic en1;
  always_ff @(posedge clk) begin en1 <= en; if (en) begin p.s <= a.s ^ b.s; p.e <= $signed({2'b0,a.e}) + $signed({2'b0,b.e}) - 7'sd15; p.p <= {|a.e,a.m} * {|b.e,b.m}; p.z <= a.e=='0 || b.e=='0; c1 <= c; end end
  logic signed [6:0] d; logic [23:0] mp, mc, al; logic signed [24:0] sum; logic [21:0] mag; logic [4:0] lz; logic signed [7:0] ne; logic big;
  always_comb begin
    mp = p.z ? '0 : {2'b0, p.p}; mc = c1.e=='0 ? '0 : {3'b0, 1'b1, c1.m, 10'b0};
    d = p.e - $signed({2'b00, c1.e}); big = d < 0;
    if (big) al = mp >> (-d > 24 ? 24 : -d); else al = mc >> (d > 24 ? 24 : d);
    sum = (big ? (c1.s ? -$signed({1'b0,mc}) : $signed({1'b0,mc})) : (p.s ? -$signed({1'b0,mp}) : $signed({1'b0,mp}))) + (big ? (p.s ? -$signed({1'b0,al}) : $signed({1'b0,al})) : (c1.s ? -$signed({1'b0,al}) : $signed({1'b0,al})));
    mag = 22'(sum < 0 ? -sum : sum); lz = lzc22(mag); ne = (big ? 8'(signed'({2'b0,c1.e})) : 8'(p.e)) + 8'sd1 - 8'(signed'({1'b0,lz}));
  end
  wire [21:0] nm = mag << lz;
  always_ff @(posedge clk) if (en1) begin ov <= ne >= 31; if (mag=='0 || ne <= 0) y <= '{s:1'b0, default:'0}; else if (ne >= 31) y <= {sum[24], 5'h1f, 10'h0}; else y <= '{s: sum[24], e: ne[4:0], m: nm[20:11] + 10'(nm[10] & (|nm[9:0] | nm[11]))}; end
endmodule
