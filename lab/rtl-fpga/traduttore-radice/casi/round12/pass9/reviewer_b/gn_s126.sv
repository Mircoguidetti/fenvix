//C clk=2
module t(input clk, input c, input [7:0] n, input [95:0] ia0, ib0, input [79:0] ia1, ib1, input [46:0] ia2, ib2, input [14:0] ia3, ib3, input [79:0] ia4, ib4, input [127:0] ia5, ib5, input [39:0] ia6, ib6, input [39:0] ia7, ib7, input [14:0] ia8, ib8, input [63:0] ia9, ib9, input [14:0] ia10, ib10, input [31:0] ia11, ib11, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output [7:0] o6, output [7:0] o7, output logic [7:0] o8, output [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
wire [98:0] s0 = -(99'(ia0) * 99'(ib0));
always_ff @(posedge clk) o0 <= {8{(s0[98] ^ n[1])}} & n;
logic [79:0] p1, q1; always_ff @(posedge clk) begin p1 <= ia1; q1 <= ib1; end
wire [82:0] s1 = 83'(p1) - 83'(q1);
always_ff @(posedge clk) o1 <= ((~s1[82] ^ c) & n[3]) ? n : ~n;
logic [46:0] p2, q2; always_ff @(posedge clk) begin p2 <= ia2; q2 <= ib2; end
wire [47:0] s2 = {1'b0, p2} - {1'b0, q2};
always_ff @(posedge clk) o2 <= {n[6:0], (s2[47] | ia2[0])};
logic [14:0] p3, q3; always_ff @(posedge clk) begin p3 <= ia3; q3 <= ib3; end
wire [15:0] s3 = {1'b0, p3} - {1'b0, q3};
always_ff @(posedge clk) o3 <= n >> ((s3[15:15] & (c & n[2])) & n[3]);
logic [79:0] p4, q4; always_ff @(posedge clk) begin p4 <= ia4; q4 <= ib4; end
wire [80:0] s4 = {1'b0, p4} + {1'b0, q4};
always_ff @(posedge clk) o4 <= ((~s4[80] | c) ^ n[3]) ? n : ~n;
logic [127:0] p5, q5; always_ff @(posedge clk) begin p5 <= ia5; q5 <= ib5; end
wire [128:0] s5 = {1'b0, p5} - {1'b0, q5};
always_ff @(posedge clk) o5 <= 8'(((s5[128] ~^ c) & n[3]) && n[0]);
logic [39:0] p6, q6; always_ff @(posedge clk) begin p6 <= ia6; q6 <= ib6; end
wire [41:0] s6 = (42'(p6) - 42'(q6)) + 42'(c);
assign o6 = (~s6[40] ^ c) ? n : ~n;
logic [39:0] p7, q7; always_ff @(posedge clk) begin p7 <= ia7; q7 <= ib7; end
wire [40:0] s7 = {1'b0, p7} - {1'b0, q7};
assign o7 = {7'd0, (~s7[40] ^ n[1])} + n;
logic [14:0] p8, q8; always_ff @(posedge clk) begin p8 <= ia8; q8 <= ib8; end
wire [17:0] s8 = 18'(p8) * 18'(q8);
always_ff @(posedge clk) if (n[5]) o8 <= 8'(!(s8[15] ~^ n[1]));
wire [64:0] s9 = (-({1'b0, ia9} * {1'b0, ib9})) + 65'(c);
assign o9 = 8'((s9[64] ^ (c & n[2])) == n[4]);
wire [16:0] s10 = 17'(ia10) + 17'(ib10);
logic [7:0] y10; always_comb begin y10 = n; if ((~s10[15] ~^ (c & n[2]))) y10 = ~n + 1; end
always_ff @(posedge clk) if (n[5]) o10 <= y10;
wire [32:0] s11 = {1'b0, ia11} + {1'b0, ib11};
always_ff @(posedge clk) o11 <= {8{(s11[32] ~^ (c & n[2]))}} & n;
endmodule
