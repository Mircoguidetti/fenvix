module g_div_707000003(input clk, input [7:0] a, b, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y0, y1, y2, y3);
 wire [7:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [7:0] Z = 0, O = 1; wire [7:0] al = a; logic [7:0] r, s; always_ff @(posedge clk) begin r <= a & 8'd3; s <= a & 8'd3; end
 function automatic [7:0] id(input [7:0] x); return x; endfunction
 always_ff @(posedge clk) y0 <= $unsigned($signed((a | (b & zero))) / $signed((a + zero)));
 always_ff @(posedge clk) y1 <= $unsigned($signed((s * O)) / $signed((s >> zero)));
 always_comb if (i[1]) y2 = one / (s + one); else y2 = b;
 always_ff @(posedge clk) y3 <= (p[i[0]] - b + b) / id(p[i[0]]);
endmodule
