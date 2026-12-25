//C clk=2
module case_268700227(input clk, input [7:0] a,b,c, input signed [7:0] s, input [31:0] q32, input [32:0] q33, input [63:0] q64, output logic [190:0] o0, output logic [80:0] o1, output logic [159:0] o2, output logic [128:0] o3);
function automatic logic [64:0] f65(); return 65'({64'hffffffffffffffff, (^c)}); endfunction
function automatic logic [95:0] f96(); return 96'((b/(c|8'h1))); endfunction
function automatic logic [128:0] f129(); return 129'(q64[1]); endfunction
wire [190:0] w0 = 191'(s[3]);
always_ff @(posedge clk) if (a[0]) o0<=w0; else o0<=o0>>1;
wire [64:0] w1 = {f129(),(~38'((&q32)))};
always_ff @(posedge clk) if (a[0]) o1<=81'({f129(),(~38'((&q32)))}); else o1<=o1>>1;
wire [159:0] w2 = 160'(s[2]);
assign o2=w2;
wire signed [127:0] w3 = (a[4] ? 128'((b/(c|8'h1))) : 128'((&a)));
always_ff @(posedge clk) o3<={w3,1'h0};
endmodule
