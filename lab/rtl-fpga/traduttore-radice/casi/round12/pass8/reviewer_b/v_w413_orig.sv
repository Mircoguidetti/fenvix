//C clk=2
module c_998800413(input clk, input [7:0] a,b,c, input signed [7:0] s, input [31:0] q32, input [32:0] q33, input [63:0] q64, output logic [191:0] o0, output logic [173:0] o1, output logic [128:0] o2, output logic [126:0] o3);
function automatic logic [64:0] f65(); return 65'(s[7]); endfunction
function automatic logic [95:0] f96(); return 96'((s-a)); endfunction
function automatic logic [128:0] f129(); return 129'((!q32)); endfunction
wire [191:0] w0 = (~192'((c-b)));
assign o0=w0;
wire [142:0] w1 = {f129(),(76'($signed(129'((|s)))) ~^ 76'h100000000)};
assign o1={w1,31'h0};
wire [128:0] w2 = (f129() & 129'h100000000000000008ec7351400000000);
assign o2=w2;
wire signed [126:0] w3 = 127'($signed(65'((a == a))));
assign o3=127'(127'($signed(65'((a == a)))));
endmodule
