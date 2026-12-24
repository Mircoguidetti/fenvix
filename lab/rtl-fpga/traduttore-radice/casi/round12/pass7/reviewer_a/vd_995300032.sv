//C clk=2@0
module case_995300032(input clk, input [7:0] a, b, output [7:0] q0, output [7:0] q1, output [7:0] q2, output [7:0] q3);
logic [7:0] g0, g1, g2, r0, r1, r2, w0;
logic [7:0] m [4];
logic [7:0] k [2];
assign w0 = r0 ^ {r1[3:0], r1[7:4]};
logic [7:0] o10;
logic [7:0] o13;
function automatic logic [7:0] f1(input logic [1:0] n, const ref logic [7:0] p2); logic [7:0] l3; l3 = (p2 & (8'h7e ^ p2)); l3 = 8'(g0); l3[3:0] = 8'(g0); if (n != 0 && l3 > 8'hc8) return f1(n-2'd1, p2) ^ ((g0 & p2) & (p2 > p2 ? p2 : g0)); return ((p2 > p2 ? g0 : g0) ^ p2); endfunction
function automatic logic [7:0] f4(input logic [1:0] n, const ref logic [7:0] p5, input logic [7:0] p6); logic [7:0] l7; l7 = p6; l7 = 8'(p6); if (n != 0) return f4(n-2'd1, p6, (p5 - (l7 ^ p5))) ^ ((8'hf8 & p5) ^ p5); return ((8'hb9 | l7) & p6); endfunction
always_ff @(posedge clk) begin logic [7:0] t8, t9; g2 = ((b + a) ^ a); t8 = a; t9 = a; t9 = ((w0 ^ r1) & (b - b)) ^ f4(1, r0, t9); o10 <= t8 ^ g2; end
always_ff @(posedge clk) begin logic [7:0] t11, t12; g1 = ((a | 8'h41) | (b | b)); t11 = b; t12 = b; t12 = b ^ f4(2, t12, ((g1 + w0) ^ (t12 & b))); g1 = f4(a[1:0], t12, ((w0 | t11) & a)) + t11; o13 <= t11 ^ g1; end
always_ff @(posedge clk) begin r0 <= a ^ r1; r1 <= r2 + b; r2 <= a; k[0] <= r0; k[1] <= k[0]; end
assign q0 = o10;
assign q1 = g2;
assign q2 = o13;
assign q3 = g1;
endmodule
