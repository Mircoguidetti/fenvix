//C clk=2
module c2040(input clk, input signed [39:0] a0, input [39:0] a1, input signed [127:0] a2, input signed [30:0] a3, input [31:0] a4, input [14:0] a5, output logic signed [95:0] o0, output logic signed [62:0] o1, output logic signed [31:0] o2, output logic [15:0] o3, output logic [14:0] o4, output logic [7:0] o5, output logic [95:0] o6);
wire [8:0] w0 = a2 - a1;
wire signed [99:0] w1 = w0 - a4;
wire signed [6:0] w2 = w0 ^ a5;
always_ff @(posedge clk) o0 <= {a1, a2};
always_comb case ($countones(a1)) -1: o1 = 65'((a4 <= a5)); a0: o1 = {3{w2}}; default: o1 = ((2 ** 2) <<< w2); endcase
always_comb case ((a5 <= 0)) 32'hffffffff: o2 = {a4, w1}; a2: o2 = $signed(w2); default: o2 = (!w2 ? (w1 >>> a0) : (a5 >>> w2)); endcase
assign o3 = ({a4, a0} | ~((!a0 ? a0 : 1'b1)));
always_comb case ((w0 <= -1)) 8'sd5: o4 = {a3, a1}; w0: o4 = (a0 + a4); default: o4 = (96'(0) && a3); endcase
always_comb case ((w2 <<< w2)) 64'h8000000000000000: o5 = ((w0 >> a4) * (a1 <<< 48)); a0: o5 = a0; default: o5 = 16'((64'd2 | -8'sd3)); endcase
always_comb case ((a0 > a4)) 8'sd5: o6 = ({w2, a4} >>> w0); a2: o6 = a0; default: o6 = $countones(a0); endcase
endmodule
