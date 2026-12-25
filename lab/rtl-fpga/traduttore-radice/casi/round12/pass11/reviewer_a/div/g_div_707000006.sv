module g_div_707000006(input clk, input [3:0] a, b, input [1:0] i, input [1:0][3:0] p, output logic [3:0] y0, y1, y2, y3);
 wire [3:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [3:0] Z = 0, O = 1; wire [3:0] al = a; logic [3:0] r, s; always_ff @(posedge clk) begin r <= a & 4'd3; s <= a & 4'd3; end
 function automatic [3:0] id(input [3:0] x); return x; endfunction
 always_comb if (i[1]) y0 = one / id((a & 4'd1)); else y0 = b;
 always_comb if (i[1]) y1 = (i[1] ? p[i[0]] : p[i[0]]) / (p[i[0]] - b + b); else y1 = b;
 always_ff @(posedge clk) y2 <= $unsigned($signed((al | (b & zero))) / $signed((al | Z)));
 always_comb if (i[1]) y3 = (on ? al : b) / (al + zero); else y3 = b;
endmodule
