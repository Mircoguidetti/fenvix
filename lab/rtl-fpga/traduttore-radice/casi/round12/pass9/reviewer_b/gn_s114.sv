//C clk=2
module t(input clk, input c, input [7:0] n, input [23:0] ia0, ib0, input [127:0] ia1, ib1, input [3:0] ia2, ib2, input [3:0] ia3, ib3, input [3:0] ia4, ib4, input [30:0] ia5, ib5, input [63:0] ia6, ib6, input [31:0] ia7, ib7, input [46:0] ia8, ib8, input [31:0] ia9, ib9, input [95:0] ia10, ib10, input [127:0] ia11, ib11, output [7:0] o0, output [7:0] o1, output logic [7:0] o2, output [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
wire [24:0] s0 = {1'b0, ia0} * {1'b0, ib0};
assign o0 = 8'(((s0[24] | 1'b1) & n[3]) != c) << 2;
logic [127:0] p1, q1; always_ff @(posedge clk) begin p1 <= ia1; q1 <= ib1; end
wire [129:0] s1 = -(130'(p1) - 130'(q1));
assign o1 = {8{(s1[129] | c)}} & n;
logic [3:0] p2, q2; always_ff @(posedge clk) begin p2 <= ia2; q2 <= ib2; end
wire [4:0] s2 = ({1'b0, p2} - {1'b0, q2}) + 5'(c);
logic [7:0] y2; always_comb begin y2 = n; if ((~s2[4] ~^ 1'b1)) y2 = ~n + 1; end
always_ff @(posedge clk) if (n[5]) o2 <= y2;
logic [3:0] p3, q3; always_ff @(posedge clk) begin p3 <= ia3; q3 <= ib3; end
wire [6:0] s3 = 7'(p3) + 7'(q3);
assign o3 = 8'((~s3[6:4] ^ c) == n[4]);
wire [4:0] s4 = {1'b0, ia4} - {1'b0, ib4};
always_ff @(posedge clk) o4 <= 8'(!(s4[4] ^ c));
wire [32:0] s5 = 33'(ia5) * 33'(ib5);
always_ff @(posedge clk) if (n[5]) o5 <= n >> (~s5[32] ^ ia5[0]);
logic [63:0] p6, q6; always_ff @(posedge clk) begin p6 <= ia6; q6 <= ib6; end
wire [66:0] s6 = (67'(p6) + 67'(q6)) + 67'(c);
always_ff @(posedge clk) o6 <= (s6[66] | c) ? n : ~n;
logic [31:0] p7, q7; always_ff @(posedge clk) begin p7 <= ia7; q7 <= ib7; end
wire [34:0] s7 = 35'(p7) * 35'(q7);
always_ff @(posedge clk) if (n[5]) o7 <= {7'd0, (s7[32] | ia7[0])} + n;
logic [46:0] p8, q8; always_ff @(posedge clk) begin p8 <= ia8; q8 <= ib8; end
wire [48:0] s8 = (49'(p8) + 49'(q8)) + 49'(c);
always_ff @(posedge clk) if (n[5]) o8 <= 8'((s8[48] | c) && n[0]);
logic [31:0] p9, q9; always_ff @(posedge clk) begin p9 <= ia9; q9 <= ib9; end
wire [32:0] s9 = -({1'b0, p9} + {1'b0, q9});
always_ff @(posedge clk) o9 <= 8'(!(~s9[32] ~^ c));
logic [95:0] p10, q10; always_ff @(posedge clk) begin p10 <= ia10; q10 <= ib10; end
wire [96:0] s10 = {1'b0, p10} - {1'b0, q10};
always_ff @(posedge clk) o10 <= n >> (s10[96] | c);
wire [130:0] s11 = 131'(ia11) + 131'(ib11);
logic [7:0] y11; always_comb begin y11 = n; if (((s11[128] ^ ia11[0]) & n[3])) y11 = ~n + 1; end
always_ff @(posedge clk) if (n[5]) o11 <= y11;
endmodule
