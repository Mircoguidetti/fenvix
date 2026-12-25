module g_div_707000005(input clk, input [7:0] a, b, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y0, y1, y2, y3);
 wire [7:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [7:0] Z = 0, O = 1; wire [7:0] al = a; logic [7:0] r, s; always_ff @(posedge clk) begin r <= a & 8'd3; s <= a & 8'd3; end
 function automatic [7:0] id(input [7:0] x); return x; endfunction
 always_comb if (i[1]) y0 = s / (r * one); else y0 = b;
 always_comb if (i[1]) y1 = s / (i[1] ? (a & 8'd1) : (a & 8'd1)); else y1 = b;
 always_comb if (i[1]) y2 = $unsigned($signed((p[i[0]] * one)) / $signed((p[i[0]] * O))); else y2 = b;
 always_comb if (i[1]) y3 = $unsigned($signed({(a & 8'd1)}) / $signed(one)); else y3 = b;
endmodule
