//C clk=2
module case_435300002(input clk, input signed [63:0] c, output logic [63:0] o0, o1, o2, output logic [99:0] o3);
wire [30:0] a = 31'h0;
wire [0:0] b = 1'h1;
wire signed [119:0] v0; 
assign v0 = 4'((31'(b) >> c[1:0]));
wire signed [31:0] v1; 
assign v1 = -({4{|(8'h0)}});
assign o0 = (((a ** 3) & $unsigned(v1)) ? 31'h1f : ^((a[c +: 1] ? (b ? b : c) : {1{33'h0}})));
always_ff @(posedge clk) o1 <= b[c];
assign o2 = ((((v1 ~^ b) == (33'h1 >= 8'h80)) * ^(8'(v1[c -: 8]))) >>> 32);
assign o3 = ($signed(({3{64'h8000000000000000}} * $unsigned(31'h40000000))) - ~^(((b[b[1:0]] / 65'h1ffffffffffffffff) | a)));
endmodule
