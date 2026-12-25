//C clk=2
module t(input clk, input c, input [7:0] n, input [31:0] ia0, ib0, input [31:0] ia1, ib1, input [3:0] ia2, ib2, input [39:0] ia3, ib3, input [63:0] ia4, ib4, input [79:0] ia5, ib5, input [30:0] ia6, ib6, input [23:0] ia7, ib7, input [39:0] ia8, ib8, input [31:0] ia9, ib9, input [127:0] ia10, ib10, input [23:0] ia11, ib11, output [7:0] o0, output [7:0] o1, output [7:0] o2, output [7:0] o3, output [7:0] o4, output [7:0] o5, output [7:0] o6, output [7:0] o7, output logic [7:0] o8, output [7:0] o9, output logic [7:0] o10, output [7:0] o11);
wire [32:0] s0 = {1'b0, ia0} + {1'b0, ib0};
assign o0 = {8{(~s0[32] | n[1])}} & n;
logic [31:0] p1, q1; always_ff @(posedge clk) begin p1 <= ia1; q1 <= ib1; end
wire [33:0] s1 = -(34'(p1) + 34'(q1));
logic [7:0] y1; always_comb begin y1 = n; if ((s1[33] ~^ ia1[0])) y1 = ~n + 1; end
assign o1 = y1;
logic [3:0] p2, q2; always_ff @(posedge clk) begin p2 <= ia2; q2 <= ib2; end
wire [4:0] s2 = {1'b0, p2} + {1'b0, q2};
assign o2 = 8'(((s2[4] ^ n[1]) & n[3]) == n[4]);
wire [40:0] s3 = {1'b0, ia3} + {1'b0, ib3};
assign o3 = n >> (s3[40] ~^ 1'b1);
logic [63:0] p4, q4; always_ff @(posedge clk) begin p4 <= ia4; q4 <= ib4; end
wire [64:0] s4 = -({1'b0, p4} + {1'b0, q4});
assign o4 = ((~s4[64] ^ c) | n[3]) ? n : ~n;
wire [80:0] s5 = {1'b0, ia5} - {1'b0, ib5};
assign o5 = 8'((s5[80] & c) && n[0]);
wire [31:0] s6 = {1'b0, ia6} + {1'b0, ib6};
assign o6 = {8{(~s6[31] ^ ia6[0])}} & n;
logic [23:0] p7, q7; always_ff @(posedge clk) begin p7 <= ia7; q7 <= ib7; end
wire [26:0] s7 = 27'(p7) + 27'(q7);
assign o7 = {7'd0, (s7[24] ~^ (c & n[2]))} + n;
wire [41:0] s8 = -(42'(ia8) + 42'(ib8));
always_ff @(posedge clk) o8 <= {n[6:0], (~s8[41] ^ ia8[0])};
logic [31:0] p9, q9; always_ff @(posedge clk) begin p9 <= ia9; q9 <= ib9; end
wire [32:0] s9 = ({1'b0, p9} + {1'b0, q9}) + 33'(c);
assign o9 = ((s9[32] & (c & n[2])) | n[3]) ? 8'd1 : n + 8'd1;
wire [130:0] s10 = 131'(ia10) + 131'(ib10);
always_ff @(posedge clk) o10 <= 8'((s10[129] ~^ c) && n[0]);
wire [26:0] s11 = (27'(ia11) - 27'(ib11)) + 27'(c);
assign o11 = {7'd0, (s11[24] ^ ia11[0])} + n;
endmodule
