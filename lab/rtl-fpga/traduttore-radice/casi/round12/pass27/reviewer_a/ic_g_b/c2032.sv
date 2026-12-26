//C clk=2
module c2032(input clk, input signed [6:0] a0, input signed [63:0] a1, input [6:0] a2, input signed [39:0] a3, input [62:0] a4, input [4:0] a5, output logic [31:0] o0, output logic [95:0] o1, output logic [31:0] o2, output logic [16:0] o3, output logic [30:0] o4, output logic signed [15:0] o5, output logic signed [14:0] o6);
wire signed [2:0] w0 = a5 * a4;
wire signed [2:0] w1 = a3 - a1;
wire signed [39:0] w2 = a5 - a5;
assign o0 = 33'((16'(a4) * $unsigned(w0)));
always_ff @(posedge clk) o1 <= a2;
always_comb case ((a1 != a1)) -8'sd3: o2 = ((-8'sd3 ** 3) > (0 >> a3)); a2: o2 = (-8'sd3 <<< a4); default: o2 = w2; endcase
always_comb case ((a4 | a0)) 8'sd5: o3 = {w1, a4}; a3: o3 = (a5 << a5); default: o3 = (~(a2) >>> (8'sd5 + a5)); endcase
always_comb case (|(a4)) -8'sd3: o4 = ((a4 ^ a4) + (a1 ** 3)); w1: o4 = (a4 || 8'sd5); default: o4 = ((1 - 3) >= (a5 & a3)); endcase
always_comb if (((33'h1ffffffff * a0) ^ w2[15:7])) o5 = ((a3 ** $unsigned(a0)) >> a2); else o5 = ((w2 - a1) >> (32'hffffffff | a0));
always_comb case ({a4, a3}) 32'hffffffff: o6 = ((a4 <<< a4) <<< a0); a4: o6 = a4; default: o6 = ({3{a0}} ^ (3 ^ w1)); endcase
endmodule
