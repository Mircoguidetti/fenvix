module u_c_p_div_2 #(parameter M = 0, S = 4, K = 1) (input clk, input [31:0] a, b, input [1:0] i, input [1:0][31:0] p, output logic [31:0] y0, y1, output logic signed [31:0] y2);
 wire [31:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [31:0] Z = 0, O = 1; wire [31:0] al = a; logic [31:0] r, s; always_ff @(posedge clk) begin r <= a & 32'd3; s <= a & 32'd3; end
 function automatic [31:0] id(input [31:0] x); return x; endfunction
 function automatic [31:0] dv(input [31:0] x, y); return x / y; endfunction
 wire signed [S-1:0] n = S'(a), d = S'(b);
 always_comb y0 = a / 32'(K);
 always_ff @(posedge clk) y1 <= ((r * one) / r);
 always_comb case (i) 0: y2 = $signed({n, {(32-S){1'b0}}}) / 32'(d); 1: y2 = 32'(n) * 32'(d) + 32'sd5; 2: y2 = (n > d) ? 32'(n) - 32'(d) : 32'(d) - 32'(n); default: y2 = 32'(n ^ d) | 32'h100; endcase
endmodule
module c_p_div_2(input clk, input [31:0] a, b, input [1:0] i, input [1:0][31:0] p, output logic [31:0] y0, y1, y2, y3, output [31:0] z0, z1, z2, z3, output signed [31:0] x0, x1);
 wire [31:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [31:0] Z = 0, O = 1; wire [31:0] al = a; logic [31:0] r, s; always_ff @(posedge clk) begin r <= a & 32'd3; s <= a & 32'd3; end
 function automatic [31:0] id(input [31:0] x); return x; endfunction
 function automatic [31:0] dv(input [31:0] x, y); return x / y; endfunction
 assign y0 = {($unsigned($signed((p[i[0]] | Z)) % $signed((p[i[0]] & {32{on}})))) == 1, 31'($unsigned($signed((p[i[0]] | Z)) % $signed((p[i[0]] & {32{on}}))))};
 assign y1 = ((((a & 32'd1) + one) / ((a & 32'd1) + one)) + 32'd1);
 assign y2 = ((a ^ b) / (a ^ b));
 always_comb if (i[1]) y3 = (s / (s - b + b)); else y3 = b;
 u_c_p_div_2 #(.M(0), .S(4), .K(1)) v0(.clk, .a(b), .b(b), .i, .p, .y0(z0), .y1(z1), .y2(x0));
 u_c_p_div_2 #(.M(0), .S(4), .K(1)) v1(.clk, .a(a), .b(b), .i, .p, .y0(z2), .y1(z3), .y2(x1));
endmodule
