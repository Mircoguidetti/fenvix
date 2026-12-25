module g_div_707000010(input clk, input [31:0] a, b, input [1:0] i, input [1:0][31:0] p, output logic [31:0] y0, y1, y2, y3);
 wire [31:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [31:0] Z = 0, O = 1; wire [31:0] al = a; logic [31:0] r, s; always_ff @(posedge clk) begin r <= a & 32'd3; s <= a & 32'd3; end
 function automatic [31:0] id(input [31:0] x); return x; endfunction
 always_ff @(posedge clk) y0 <= $unsigned($signed((s + one)) / $signed((s >> zero)));
 always_ff @(posedge clk) y1 <= (off ? b : (a & 32'd1)) / ((a & 32'd1) + zero);
 always_ff @(posedge clk) y2 <= one / (s + one);
 always_comb if (i[1]) y3 = (r & {32{on}}) / (r | (b & zero)); else y3 = b;
endmodule
