module g_div_707000016(input clk, input [15:0] a, b, input [1:0] i, input [1:0][15:0] p, output logic [15:0] y0, y1, y2, y3);
 wire [15:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [15:0] Z = 0, O = 1; wire [15:0] al = a; logic [15:0] r, s; always_ff @(posedge clk) begin r <= a & 16'd3; s <= a & 16'd3; end
 function automatic [15:0] id(input [15:0] x); return x; endfunction
 always_comb if (i[1]) y0 = (p[i[0]] * one) / r; else y0 = b;
 always_comb if (i[1]) y1 = $unsigned($signed((r >> zero)) / $signed((r >> zero))); else y1 = b;
 assign y2 = (r * one) / r;
 always_ff @(posedge clk) y3 <= (a & 16'd1) / (a & 16'd1);
endmodule
