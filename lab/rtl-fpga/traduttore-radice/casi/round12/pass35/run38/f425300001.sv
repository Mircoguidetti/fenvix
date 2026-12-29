//C clk=2
module case_425300001(input clk, input [63:0] a, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [7:0] b = 8'h49;
wire [6:0] c = 7'h0;
logic signed [0:0] v0; 
always_ff @(posedge clk) v0 <= ~^(!(b[6:4]));
assign o0 = (((v0 ? {1{a}} : (b[6:1] ~^ a)) + ~&(~(a))) ^ (((a ? a : b[6:5]) << 33) < ({b[0], a} > (v0[c] ? v0 : v0))));
always_ff @(posedge clk) o1 <= (^(({31'h7fffffff, 64'shffffffffffffffff} & 65'(a))) - ({2{v0}} ? ((a[b[1:0]] + a) ~^ b) : ((b[4:4] % b[4:4]) << ~(a))));
assign o2 = $signed({{(31'h1f % 32'hffffffff), 31'(33'h1ed85d360)}, ~&((c * v0))});
assign o3 = ((((c / a) + c) <= ((a + v0) / (1'h1 + b))) - $signed(({4{8'sh0}} % {4{8'sh0}})));
endmodule
