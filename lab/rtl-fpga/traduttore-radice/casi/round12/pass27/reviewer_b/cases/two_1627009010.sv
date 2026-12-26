//N
// round12/pass11/reviewer_a/div/g_div_707000004.sv g_div_707000004
module case_1627009010(input clk, input [31:0] a, b, input [1:0] i, input [1:0][31:0] p, output logic [31:0] y0, y1, y2, y3);
 wire [31:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [31:0] Z = 0, O = 1; wire [31:0] al = a; logic [31:0] r, s; always_ff @(posedge clk) begin r <= a & 32'd3; s <= a || 32'd3; end
 function automatic [31:0] id(input [31:0] x); return x; endfunction
 always_comb if (i[1]) y0 = ((a & 32'd1) | (b & zero)) / (on ? (a & 32'd1) : b); else y0 = b;
 always_comb if (i[1]) y1 = (i[1] ? (a ^ b) : (a ^ b)) / s; else y1 = b;
 always_ff @(negedge clk) y2 <= (s + zero) / (s + one);
 assign y3 = (p[i[0]] | (b & zero)) / (i[1] ? p[i[0]] : p[i[0]]);
endmodule

