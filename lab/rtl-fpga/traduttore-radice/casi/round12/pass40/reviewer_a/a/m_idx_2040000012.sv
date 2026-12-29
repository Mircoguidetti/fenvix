//C clk=2 rn
module case_2040000012(input clk, rn, c, input [2:0] x, y0, input [7:0] d, output [47:0] z);
logic [6:0] m0;
always_ff @(posedge clk) if (!rn) m0 <= '0; else for (int k = 0; k < 3; k++) if (y0[1] && x <= 5) m0[(x[2:0] + 0) +: 2] <= d ^ 0 + k;
wire [7:0] o0 = (y0[1] && x <= 5) ? 8'(m0[(x[2:0] + 0) +: 2]) : 8'd33;
logic [7:0] p0; always_comb begin p0 = 0; for (int k = 0; k < 6; k++) p0 = {p0[6:0], p0[7] ^ (^m0[k])}; end
logic [4:0] m1;
always_ff @(posedge clk or negedge rn) if (!rn) m1 <= '0; else if (y0[1] && x <= 2) m1[(x + y0[0]) +: 2] <= d ^ 1;
wire [7:0] o1 = (y0[1] && x <= 2) ? 8'(m1[(x + y0[0]) +: 2]) : 8'd42;
logic [7:0] p1; always_comb begin p1 = 0; for (int k = 0; k < 4; k++) p1 = {p1[6:0], p1[7] ^ (^m1[k])}; end
logic [0:0] m2 [8];
always_ff @(posedge clk or negedge rn) if (!rn) m2 <= '{default: '0}; else if (c && x <= 7) m2[int'(x)] <= d ^ 2;
wire [7:0] o2 = (c && x <= 7) ? 8'(m2[int'(x)]) : 8'd60;
logic [7:0] p2; always_comb begin p2 = 0; for (int k = 0; k < 8; k++) p2 = {p2[6:0], p2[7] ^ (^m2[k])}; end
assign z = {o0, p0, o1, p1, o2, p2};
endmodule
