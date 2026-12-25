//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [95:0] o0, output logic [63:0] o1, output logic [64:0] o2, output logic signed [31:0] o3, output logic signed [95:0] o4, output logic [95:0] o5, output logic signed [15:0] o6, output logic signed [63:0] o7);

function automatic logic [64:0] f2(logic [64:0] a, logic signed [16:0] b); return a * b; endfunction
function automatic logic [95:0] f5(logic [16:0] a, logic [31:0] b); return a >> b; endfunction
wire signed [64:0] p0a; wire signed [64:0] p0b; k #(65) u0a(65'shffffffffffffffff,p0a); k #(65) u0b(65'sh14ec9bc56d7049530,p0b); assign o0 = ((p0a <<< p0b)) ^ is;
always_comb begin logic [63:0] a; logic [63:0] b; a = 64'hcf3bca07ee193006; b = 64'hffffffffffffffff; o1 = ((a >> b)) ^ iu; end
assign o2 = f2(65'h0, 17'sh1ffff) + iu;
always_comb begin logic signed [31:0] a; logic signed [15:0] b; b = 16'sh7fff; case (iu[1:0]) 0: a = 32'sh80000000; 1: a = 32'sh80000000; default: a = 32'sh64bcf577; endcase o3 = (~(a % b)) + is; end
always_comb begin logic signed [31:0] a; logic signed [31:0] b; o4 = 0; for (int k = -2; k < 3; k++) begin a = 32'sh3; b = 32'(k); o4 = o4 ^ ((~(a >>> b)) ^ is); end end
assign o5 = f5(17'h1, 32'h0) ^ iu;
always_comb begin logic signed [15:0] a; logic signed [15:0] b; o6 = 0; for (int k = -2; k < 3; k++) begin a = 16'sh3; b = 16'(k); o6 = o6 ^ ((-(a <<< b)) + is); end end
always_comb begin logic signed [32:0] a, c; logic [32:0] b; c = 33'shffffffff; b = 33'h18b923a56; a = c ^ (c ^ 33'sha7aeef35); o7 = ((a >>> b)) ^ iu; end
endmodule
