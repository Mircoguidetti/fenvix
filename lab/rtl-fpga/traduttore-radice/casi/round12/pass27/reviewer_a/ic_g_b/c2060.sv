//C clk=2
module c2060(input clk, input signed [31:0] a0, input [69:0] a1, input [95:0] a2, input signed [14:0] a3, input signed [15:0] a4, input signed [4:0] a5, output logic [31:0] o0, output logic [31:0] o1, output logic [2:0] o2, output logic signed [99:0] o3, output logic signed [4:0] o4, output logic [7:0] o5, output logic signed [8:0] o6);
wire signed [39:0] w0 = a4 - a4;
wire signed [2:0] w1 = a4 * a4;
wire [2:0] w2 = a4 ^ a0;
always_ff @(posedge clk) o0 <= (((w1 ^ w2) <<< 11) + (8'(a2) ^ (!w1 ? w1 : w0)));
always_comb case (3'(a1)) 1'b1: o1 = ({3{w2}} << a0); w0: o1 = (w1 >>> w2); default: o1 = (48'(0) - (a3 >= a2)); endcase
always_ff @(posedge clk) o2 <= ({a1, a4} <= ({w0, w1} ^ (|a4 ? a2 : 8'sd5)));
always_comb if (|((!w2 ? a5 : w2))) o3 = ((a0 < w0) & 15'(1)); else o3 = ((1'b1 <<< a0) <<< 3);
assign o4 = (((1 >> w2) >= (w0 <<< 6)) + 2'(7'(a4)));
always_comb if ((2 ** a3)) o5 = $countones(a0); else o5 = ((a4 >> 32) != (!w1 ? a0 : a2));
always_comb if (3'((1 <<< a5))) o6 = (|w2 ? (w1 + 1'b1) : (a4 & a5)); else o6 = (|a5 ? (w2 | 64'h8000000000000000) : (w2 & a3));
endmodule
