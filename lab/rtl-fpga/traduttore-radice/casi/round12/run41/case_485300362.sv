//C clk=2
module case_485300362(input clk, input [7:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [99:0] a = 100'h0;
wire [127:0] b = 128'h80;
wire signed [31:0] v0; 
assign v0 = (c < ~&(~&(a[0])));
logic signed [119:0] v1; 
always_ff @(posedge clk) v1 <= (((a || 8'hff) >>> (b[(c * 3) +: 2] || b)) + 33'((33'sh100000000 != v0)));
assign o0 = {({(v0 === b[3 -: 33]), {v0, a}} >>> c), (2 ** 3)};
always_ff @(posedge clk) o1 <= (-($unsigned((v1 ** 3))) * &({1{(70'sh3fffffffffffffffff >> c)}}));
assign o2 = (((a[36:20] >>> 65) + -(2'sh1)) ? {2{((32'shb2cabbd4 - v1[c -: 33]) - (c[c +: 1] != a[94:92]))}} : v0[(c * 3) +: 8]);
assign o3 = (v0[0] >>> c);
endmodule
