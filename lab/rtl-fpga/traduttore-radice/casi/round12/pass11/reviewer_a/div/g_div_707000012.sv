module g_div_707000012(input clk, input [15:0] a, b, input [1:0] i, input [1:0][15:0] p, output logic [15:0] y0, y1, y2, y3);
 wire [15:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [15:0] Z = 0, O = 1; wire [15:0] al = a; logic [15:0] r, s; always_ff @(posedge clk) begin r <= a & 16'd3; s <= a & 16'd3; end
 function automatic [15:0] id(input [15:0] x); return x; endfunction
 assign y0 = $unsigned($signed((a & {16{on}})) / $signed((a >> zero)));
 always_comb if (i[1]) y1 = (r + zero) / (r & {16{on}}); else y1 = b;
 assign y2 = (p[i[0]] & {16{on}}) / (p[i[0]] * one);
 always_ff @(posedge clk) y3 <= (i[1] ? al : al) / s;
endmodule
