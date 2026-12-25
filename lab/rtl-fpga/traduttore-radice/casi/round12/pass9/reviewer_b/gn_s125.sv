//C clk=2
module t(input clk, input c, input [7:0] n, input [63:0] ia0, ib0, input [23:0] ia1, ib1, input [63:0] ia2, ib2, input [127:0] ia3, ib3, input [63:0] ia4, ib4, input [23:0] ia5, ib5, input [62:0] ia6, ib6, input [3:0] ia7, ib7, input [23:0] ia8, ib8, input [127:0] ia9, ib9, input [95:0] ia10, ib10, input [63:0] ia11, ib11, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output [7:0] o3, output [7:0] o4, output [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
wire [64:0] s0 = -({1'b0, ia0} - {1'b0, ib0});
always_ff @(posedge clk) o0 <= 8'((s0[64] | (c & n[2])) != c) << 2;
logic [23:0] p1, q1; always_ff @(posedge clk) begin p1 <= ia1; q1 <= ib1; end
wire [26:0] s1 = -(27'(p1) - 27'(q1));
always_ff @(posedge clk) if (n[5]) o1 <= {n[6:0], ((s1[24] & 1'b1) ^ n[3])};
wire [66:0] s2 = 67'(ia2) - 67'(ib2);
always_ff @(posedge clk) o2 <= {8{(s2[64] & c)}} & n;
logic [127:0] p3, q3; always_ff @(posedge clk) begin p3 <= ia3; q3 <= ib3; end
wire [128:0] s3 = {1'b0, p3} - {1'b0, q3};
assign o3 = {8{(s3[128] ^ (c & n[2]))}} & n;
wire [66:0] s4 = 67'(ia4) - 67'(ib4);
assign o4 = 8'((s4[64] | c) != c) << 2;
logic [23:0] p5, q5; always_ff @(posedge clk) begin p5 <= ia5; q5 <= ib5; end
wire [26:0] s5 = -(27'(p5) + 27'(q5));
assign o5 = 8'((s5[24] ^ 1'b1) != c) << 2;
wire [63:0] s6 = {1'b0, ia6} + {1'b0, ib6};
always_ff @(posedge clk) o6 <= {n[6:0], (~s6[63] ^ c)};
logic [3:0] p7, q7; always_ff @(posedge clk) begin p7 <= ia7; q7 <= ib7; end
wire [4:0] s7 = {1'b0, p7} + {1'b0, q7};
always_ff @(posedge clk) if (n[5]) o7 <= ((~s7[4] ~^ c) & n[3]) ? n : ~n;
wire [24:0] s8 = ({1'b0, ia8} - {1'b0, ib8}) + 25'(c);
always_ff @(posedge clk) o8 <= {n[6:0], (s8[24] ^ c)};
wire [128:0] s9 = {1'b0, ia9} - {1'b0, ib9};
always_ff @(posedge clk) o9 <= {7'd0, (s9[128] & c)} + n;
wire [96:0] s10 = (-({1'b0, ia10} - {1'b0, ib10})) + 97'(c);
always_ff @(posedge clk) o10 <= 8'((s10[96] ^ c) == n[4]);
wire [64:0] s11 = ({1'b0, ia11} + {1'b0, ib11}) + 65'(c);
always_ff @(posedge clk) o11 <= 8'(((s11[64] ^ (c & n[2])) ^ n[3]) != c) << 2;
endmodule
