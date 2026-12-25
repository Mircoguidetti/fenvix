module g_div_707000019(input clk, input [31:0] a, b, input [1:0] i, input [1:0][31:0] p, output logic [31:0] y0, y1, y2, y3);
 wire [31:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [31:0] Z = 0, O = 1; wire [31:0] al = a; logic [31:0] r, s; always_ff @(posedge clk) begin r <= a & 32'd3; s <= a & 32'd3; end
 function automatic [31:0] id(input [31:0] x); return x; endfunction
 always_ff @(posedge clk) y0 <= (p[i[0]] * one) / (p[i[0]] | (b & zero));
 always_comb if (i[1]) y1 = (al >> zero) / al; else y1 = b;
 always_comb if (i[1]) y2 = $unsigned($signed((r | Z)) / $signed((r + zero))); else y2 = b;
 always_comb if (i[1]) y3 = (al + one) / (on ? al : b); else y3 = b;
endmodule
