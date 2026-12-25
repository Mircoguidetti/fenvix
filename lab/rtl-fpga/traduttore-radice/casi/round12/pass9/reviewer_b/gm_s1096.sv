//C clk=2
module t(input clk, input [31:0] in, output [69:0] o0, output logic [0:0] o1, output [0:0] o2, output [0:0] o3, output [0:0] o4, output [69:0] o5, output logic [32:0] o6, output [7:0] o7, output [69:0] o8);
logic [32:0] a0;
logic [30:0] a1;
logic [36:0] a2;
logic [94:0] a3;
logic c, e; logic [3:0] n;
function automatic logic [30:0] f1(logic [30:0] p, q); return p - q; endfunction
wire [94:0] s2 = (95'(a3) - 95'(a1));
wire [36:0] s8 = (37'(a2) - 37'(a3));
always_ff @(posedge clk) a0 <= 33'({in,in,in,in,in});
always_ff @(posedge clk) a1 <= 31'({5{in}}*3);
always_ff @(posedge clk) a2 <= 37'({5{in}}*3);
always_ff @(posedge clk) a3 <= 95'({in,in,in,in,in});
always_ff @(posedge clk) begin c <= in[7]; e <= in[8]; n <= in[12:9]; end
assign o0 = 64'(1'((31'(a1) * 31'(a2)) >> 0)) << n;
always_ff @(posedge clk) o1 <= {1'(f1(31'(a1),31'(a2)) >> 22), 1'(f1(31'(a1),31'(a2)) >> 22)} ^ {n, n};
assign o2 = 96'(s2[32+:63]) + 96'(n);
assign o3 = c ? 1'((31'(a1) ~^ 31'(a0)) >> 30) : ~1'((31'(a1) ~^ 31'(a0)) >> 30);
assign o4 = 64'(1'((-(95'(a3) & 95'(a0))) >> 94)) << n;
assign o5 = (1'((-(37'(a2) + 37'(a0))) >> 36) ^ 1'(n)) == 1'({4{e}});
always_ff @(posedge clk) o6 <= 1'((37'(a2) * 37'(a0)) >> 35) ^ 1'({1{c}});
assign o7 = {c, 2'((~(95'(a3) & 95'(a2))) >> 32), n};
assign o8 = ^{s8[36+:1], n};
endmodule
