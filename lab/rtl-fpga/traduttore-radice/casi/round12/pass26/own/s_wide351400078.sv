//C clk=2
module case_351400078(input clk, input [30:0] a, input signed [7:0] b, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire signed [64:0] v0; 
assign v0 = (~^((b > a)) % ~^((b > a)));
wire [63:0] v1; 
assign v1 = 33'((1'(70'sh3fffffffffffffffff) & {4{70'h46}}));
assign o0 = ((~((v0 ? 32'sh80000000 : v1)) % 2'sh2) && (2 ** c));
always_ff @(posedge clk) o1 <= (2 ** c);
assign o2 = ($signed({{3{c}}, (b >> c[1:0])}) << ((~(v1) <<< 63) >= ((v1 >>> 32) >> c)));
assign o3 = ((65'((c | b)) == (-(a) % 1'h0)) & ((&(b) / 90'(v1)) / ((31'sh1f >= c) ~^ (a[c +: 31] - c[c]))));
endmodule
