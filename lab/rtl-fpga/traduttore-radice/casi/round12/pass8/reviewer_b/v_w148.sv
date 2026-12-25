//C clk=2
module t(input clk, input [7:0] a,b,c, input signed [7:0] s, input [31:0] q32, input [32:0] q33, input [63:0] q64, output logic [84:0] o0, output logic [95:0] o1, output logic [143:0] o2, output logic [127:0] o3);
function automatic logic [64:0] f65(); return 65'({64'hffffffffffffffff, $signed(a[1:0])}); endfunction
function automatic logic [95:0] f96(); return 96'((a-a)); endfunction
function automatic logic [128:0] f129(); return 129'({64'hffffffffffffffff, a[5]}); endfunction
wire signed [69:0] w0 = (70'((c < b)) ~^ 70'h3fffffffff00000000);
assign o0={w0,15'h0};
wire [95:0] w1 = (a[1] ? (~96'((q33-q64))) : (~96'((b/(c|8'h1)))));
assign o1=96'((a[1] ? (~96'((q33-q64))) : (~96'((b/(c|8'h1))))));
wire [142:0] w2 = 143'((&q32));
always_ff @(posedge clk) if (a[0]) o2<={w2,1'h0}; else o2<=o2>>1;
wire [126:0] w3 = 127'((^a));
always_ff @(posedge clk) o3<={w3,1'h0};
endmodule
