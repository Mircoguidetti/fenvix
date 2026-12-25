//C clk=2
module t(input clk, input [31:0] in, output [0:0] o0, output logic [8:0] o1, output [8:0] o2, output logic [8:0] o3, output logic [0:0] o4, output [7:0] o5, output logic [8:0] o6, output logic [7:0] o7, output logic [7:0] o8, output [39:0] o9);
logic [31:0] a0;
logic [95:0] a1;
logic [8:0] a2;
logic c, e; logic [7:0] n;
wire [64:0] s0 = 65'(a0) + 65'(a2);
wire [96:0] s1 = 97'(a0) - 97'(s0);
wire [128:0] s2 = ~129'(s1);
wire [64:0] s3 = c ? 65'(a2) : 65'(s2);
always_ff @(posedge clk) a0 <= 32'({in,in,in,in,in});
always_ff @(posedge clk) a1 <= 96'({in,~in,in,~in,in});
always_ff @(posedge clk) a2 <= 9'({in,~in,in,~in,in});
always_ff @(posedge clk) begin c <= in[7]; e <= in[8]; n <= in[16:9]; end
assign o0 = $countones({((n[1] ^ s1[0]) ^ n[3]), s2[128]});
always_ff @(posedge clk) o1 <= 8'(e) + n;
assign o2 = n >> ((s1[96] ^ c));
always_ff @(posedge clk) o3 <= (s1[95] ^ a2[7]);
always_ff @(posedge clk) o4 <= {n, (((e & n[2]) | (s0[0] | s3[64])) ^ s3[64])};
assign o5 = (~(s3[64] | s0[64]));
always_ff @(posedge clk) o6 <= {8{(s2[127] ^ (s2[128:126] == 2))}} & n;
always_ff @(posedge clk) o7 <= 8'(((n[2] ^ n[3]) == (e == s0[23]))) + n;
always_ff @(posedge clk) o8 <= !(((s3[64] & n[0]) | s0[64]));
assign o9 = (s1[96:93] != 2) && a0[10];
endmodule
