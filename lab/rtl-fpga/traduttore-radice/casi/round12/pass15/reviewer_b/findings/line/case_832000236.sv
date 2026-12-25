module u_case_832000236 #(parameter M = 0, S = 4, K = 1) (input clk, input [15:0] a, b, input [1:0] i, input [1:0][15:0] p, output logic [15:0] y0, y1, output logic signed [31:0] y2);
 wire [15:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [15:0] Z = 0, O = 1; wire [15:0] al = a; logic [15:0] r, s;
`line 7 "x.v" 0
 always_ff @(posedge clk) begin r <= a & 16'd3; s <= a & 16'd3; end
 function automatic [15:0] id(input [15:0] x); return x; endfunction
 function automatic [15:0] dv(input [15:0] x, y); return x / y; endfunction
 wire signed [S-1:0] n = S'(a), d = S'(b);
`line 7 "x.v" 0
 always_comb y0 = a / 16'(K);
`line 7 "x.v" 0
 always_ff @(posedge clk) y1 <= (id(r) / (r | Z));
`line 7 "x.v" 0
 always_comb case (i) 0: y2 = $signed({n, {(32-S){1'b0}}}) / 32'(d); 1: y2 = 32'(n) * 32'(d) + 32'sd5; 2: y2 = (n > d) ? 32'(n) - 32'(d) : 32'(d) - 32'(n); default: y2 = 32'(n ^ d) | 32'h100; endcase
endmodule
module case_832000236(input clk, input [15:0] a, b, input [1:0] i, input [1:0][15:0] p, output logic [15:0] y0, y1, y2, y3, output [15:0] z0, z1, z2, z3, output signed [31:0] x0, x1);
 wire [15:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [15:0] Z = 0, O = 1; wire [15:0] al = a; logic [15:0] r, s;
`line 7 "x.v" 0
 always_ff @(posedge clk) begin r <= a & 16'd3; s <= a & 16'd3; end
 function automatic [15:0] id(input [15:0] x); return x; endfunction
 function automatic [15:0] dv(input [15:0] x, y); return x / y; endfunction
`line 7 "x.v" 0
 assign y0 = (id(r) / {r});
`line 7 "x.v" 0
 always_comb if (i[1]) y1 = (((off ? b : al) / one) + 16'd1); else y1 = b;
`line 7 "x.v" 0
 always_ff @(posedge clk) y2 <= dv((a ^ b), s);
`line 7 "x.v" 0
 always_ff @(posedge clk) y3 <= ((a >> zero) / r);
 u_case_832000236 #(.M(0), .S(16), .K(3)) v0(.clk, .a(a), .b(b), .i, .p, .y0(z0), .y1(z1), .y2(x0));
 u_case_832000236 #(.M(0), .S(4), .K(3)) v1(.clk, .a(a), .b(b), .i, .p, .y0(z2), .y1(z3), .y2(x1));
endmodule
