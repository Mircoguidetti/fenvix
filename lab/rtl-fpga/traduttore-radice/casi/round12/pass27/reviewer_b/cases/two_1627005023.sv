//N
// round12/pass11/reviewer_a/div/g_div_707000002.sv g_div_707000002
module case_1627005023(input ck_m, input clk, input [7:0] a, b, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y0, y1, y2, y3);
 wire [7:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [7:0] Z = 0, O = 1; wire [7:0] al = a; logic [7:0] r, s; always_ff @(negedge clk) begin r <= a & 8'd3; s <= a & 8'd3; end
 function automatic [7:0] id(input [7:0] x); return x; endfunction
 always_comb if (i[1]) y0 = (p[i[0]] * O) / (p[i[0]] | Z); else y0 = b;
 always_ff @(posedge ck_m) y1 <= (al + zero) / (on ? al : b);
 always_comb if (i[1]) y2 = (al | Z) / {al}; else y2 = b;
 assign y3 = (a ^ zero) / (a | (b & zero));
endmodule

