//C clk=2
module k #(int W=1)(input [W-1:0] x, output [W-1:0] y); assign y = x; endmodule
module t(input clk, input [2:0] iu, input signed [2:0] is, output logic signed [15:0] o0, output logic signed [31:0] o1, output logic signed [95:0] o2, output logic [4:0] o3, output logic signed [95:0] o4, output logic signed [47:0] o5, output logic [7:0] o6, output logic signed [95:0] o7);


always_comb begin logic signed [15:0] a, c; logic [15:0] b; c = 16'shf10a; b = 16'hdb84; a = c ^ (c ^ 16'sh0); o0 = (~(a == b)) + iu; end
always_comb begin logic signed [31:0] a; logic signed [31:0] b; a = 32'sh80000000; b = 32'shffffffff; o1 = (-(a / b)) ^ is; end
always_comb begin logic signed [16:0] a; logic signed [30:0] b; a = 17'sh2; b = 31'sh7ffffffe; if (iu[0]) a = 17'sh6e00; o2 = (-(a > b)) + is; end
wire [3:0] p3a; wire [3:0] p3b; k #(4) u3a(4'h1,p3a); k #(4) u3b(4'h0,p3b); assign o3 = ((p3a * p3b)) ^ iu;
always_comb begin logic signed [47:0] a; logic [3:0] b; a = 48'sh800000000000; b = 4'h8; if (iu[0]) a = 48'sh148e548bc186; o4 = ((a <<< b)) ^ iu; end
always_comb begin logic signed [47:0] a; logic [31:0] b; a = 48'sh3; b = 32'h53cb8e08; o5 = (~(a <= b)) + iu; end
always_comb begin logic [7:0] a; logic [7:0] b; a = 8'h84; b = 8'h2; if (iu[0]) a = 8'h7f; o6 = ((a >> b)) ^ iu; end
wire signed [3:0] p7a; wire [30:0] p7b; k #(4) u7a(4'sh8,p7a); k #(31) u7b(31'h3,p7b); assign o7 = (-(p7a % p7b)) ^ iu;
endmodule
