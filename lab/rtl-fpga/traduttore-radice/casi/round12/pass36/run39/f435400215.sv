//C clk=2
module case_435400215(input clk, input signed [30:0] a, input [7:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire signed [64:0] v0; 
assign v0 = b;
logic signed [32:0] v1; 
always_ff @(posedge clk) v1 <= b[c];
assign o0 = $unsigned({1{{(v1[17:17] >= v0[0]), (a & 1'sh0)}}});
always_ff @(posedge clk) o1 <= (({2{(v0[(c + 1) +: 1] * 64'sh0)}} != ($unsigned(c) % {v0[c +: 1], 33'sh1ffffffff})) && $unsigned(({3{b}} % 65'h0)));
assign o2 = (64'((c >>> 1)) ^ ($unsigned((v1 ^ v0)) % 2'h2));
assign o3 = (((v0[9:0] ? ^(70'sh1) : $signed(31'sh1)) - ((32'h20 * a) >>> c)) >> 100);
endmodule
