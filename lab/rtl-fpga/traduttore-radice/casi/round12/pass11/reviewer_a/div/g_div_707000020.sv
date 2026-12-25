module g_div_707000020(input clk, input [7:0] a, b, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y0, y1, y2, y3);
 wire [7:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [7:0] Z = 0, O = 1; wire [7:0] al = a; logic [7:0] r, s; always_ff @(posedge clk) begin r <= a & 8'd3; s <= a & 8'd3; end
 function automatic [7:0] id(input [7:0] x); return x; endfunction
 always_ff @(posedge clk) y0 <= $unsigned($signed(((a ^ b) & {8{on}})) / $signed(s));
 always_comb if (i[1]) y1 = ((a & 8'd1) + zero) / (a & 8'd1); else y1 = b;
 always_ff @(posedge clk) y2 <= (r | (b & zero)) / (r + zero);
 assign y3 = one / (a * one);
endmodule
