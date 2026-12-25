//C clk=2
module case_268700090(input clk, input [7:0] a,b,c, input signed [7:0] s, input [31:0] q32, input [32:0] q33, input [63:0] q64, output logic [95:0] o0, output logic [175:0] o1, output logic [112:0] o2, output logic [208:0] o3);
function automatic logic [64:0] f65(); return 65'h0; endfunction
function automatic logic [95:0] f96(); return 96'({64'hffffffffffffffff, (!q64)}); endfunction
function automatic logic [128:0] f129(); return 129'({64'hffffffffffffffff, (s >= q32)}); endfunction
wire signed [95:0] w0 = 96'((32'h80000000/(q32|32'h1)));
always_ff @(posedge clk) o0<=w0;
wire [159:0] w1 = (160'((q32 >= q32)) | 160'ha17593b0000000000000000);
assign o1={w1,16'h0};
wire signed [96:0] w2 = (((97'((|a)) >> 33) & 97'h1000000010000000080000000) | 97'h468a4b50ffffffff00000001);
always_ff @(posedge clk) if (a[0]) o2<={w2,16'h0}; else o2<=o2>>1;
wire [192:0] w3 = (a[6] ? f65() : {67'($signed(a[1:0])),126'((32'h80000000/(q32|32'h1)))});
assign o3=w3;
endmodule
