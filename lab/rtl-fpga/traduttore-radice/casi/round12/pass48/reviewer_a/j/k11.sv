module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
function automatic logic [7:0] sel(input logic v, stall, input logic [7:0] d, q); sel = q; if (stall && v) return q; if (v) begin sel = d; if (stall) return q; if (d == 0) sel = 8'd1; end sel = sel ^ 8'h80; endfunction assign y = sel(en, e2, a, b), z = c;
endmodule
