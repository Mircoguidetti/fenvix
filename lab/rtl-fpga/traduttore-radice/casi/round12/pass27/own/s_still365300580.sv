//C clk=2
module case_365300580(input clk, input z, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [99:0] a = 100'h1;
wire [32:0] b = 33'h0;
wire signed [2:0] c = 3'h3;
wire [32:0] v0; 
assign v0 = {3{(90'(16'h8000) ^ (b[b[1:0]] ~^ 16'sh1))}};
wire signed [7:0] v1; 
assign v1 = $signed({1{~^(v0[a[2:0] -: 1])}});
assign o0 = {31'sh0, v0};
always_ff @(posedge clk) o1 <= (({1{(2'h3 << v1)}} || v0) <= c);
assign o2 = 1'h1;
assign o3 = (~&(((v1[0] >> 32) / -(c[c]))) - (a - 8'((b != 2'sh2))));
endmodule
