module g_div_707000013(input clk, input [3:0] a, b, input [1:0] i, input [1:0][3:0] p, output logic [3:0] y0, y1, y2, y3);
 wire [3:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [3:0] Z = 0, O = 1; wire [3:0] al = a; logic [3:0] r, s; always_ff @(posedge clk) begin r <= a & 4'd3; s <= a & 4'd3; end
 function automatic [3:0] id(input [3:0] x); return x; endfunction
 assign y0 = s / (r + zero);
 always_comb if (i[1]) y1 = (p[i[0]] + one) / (on ? p[i[0]] : b); else y1 = b;
 always_comb if (i[1]) y2 = $unsigned($signed(((a & 4'd1) * one)) / $signed(((a & 4'd1) - b + b))); else y2 = b;
 always_ff @(posedge clk) y3 <= one / ((a & 4'd1) >> zero);
endmodule
