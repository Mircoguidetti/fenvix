//C clk=2
module case_435300945(input clk, input signed [32:0] a, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [0:0] b = 1'h1;
wire signed [63:0] c = 64'h8000000000000000;
logic signed [7:0] v0; 
always_ff @(posedge clk) v0 <= $signed((a ? (b && a) : 65'h1000750cad146ea53));
wire [119:0] v1; 
assign v1 = {2{b}};
assign o0 = &((((c + a) >= a) + (4'(b[0]) <= (b ? v1[c -: 1] : v0))));
always_ff @(posedge clk) o1 <= (~^(1'sh1) % $signed(({4{b}} / 33'h1)));
assign o2 = (({2{(b[0] ** 3)}} < ((16'sh89f2 >= c[56:41]) >>> c[51:0])) == ~&(({b, b[c]} - {3{v0[6:3]}})));
assign o3 = v1[112:108];
endmodule
